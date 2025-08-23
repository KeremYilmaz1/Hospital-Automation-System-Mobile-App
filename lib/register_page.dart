import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for form fields
  final TextEditingController _tcController = TextEditingController();
  final TextEditingController _adController = TextEditingController();
  final TextEditingController _soyadController = TextEditingController();
  final TextEditingController _babaAdiController = TextEditingController();
  final TextEditingController _dogumYeriController = TextEditingController();
  final TextEditingController _telNoController = TextEditingController();
  final TextEditingController _adresController = TextEditingController();
  final TextEditingController _ilController = TextEditingController();
  final TextEditingController _ilceController = TextEditingController();

  String? _cinsiyet; // E or K
  DateTime? _dogumTarihi;

  // Show date picker for doğum tarihi
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _dogumTarihi) {
      setState(() {
        _dogumTarihi = picked;
      });
    }
  }

  Future<void> _registerPatient() async {
    if (!_formKey.currentState!.validate() || _cinsiyet == null || _dogumTarihi == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lütfen tüm alanları eksiksiz doldurun.")),
      );
      return;
    }

    final response = await http.post(
      Uri.parse("http://192.168.1.101/flutter_api/add_patient.php"),
      body: {
        "TC_NO": _tcController.text,
        "AD": _adController.text,
        "SOY_AD": _soyadController.text,
        "BABA_ADI": _babaAdiController.text,
        "DOGUM_YERI": _dogumYeriController.text,
        "DOGUM_TARIHI": _dogumTarihi!.toIso8601String().split("T")[0],
        "CINSIYET": _cinsiyet!,
        "TEL_NO": _telNoController.text,
        "ADRES": _adresController.text,
        "IL": _ilController.text,
        "ILCE": _ilceController.text,
      },
    );

    final data = jsonDecode(response.body);
    String message = data["success"] == true
        ? "Kayıt başarılı!"
        : "Kayıt başarısız: ${data["message"]}";
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Yeni Kayıt"),
        backgroundColor: Colors.amberAccent,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // TC NO
              TextFormField(
                controller: _tcController,
                keyboardType: TextInputType.number,
                maxLength: 11,
                decoration: InputDecoration(
                  labelText: "TC No",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.length != 11 ? "11 haneli TC girin" : null,
              ),
              SizedBox(height: 20),

              // Ad
              TextFormField(
                controller: _adController,
                decoration: InputDecoration(
                  labelText: "Ad",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? "Ad alanı boş olamaz" : null,
              ),
              SizedBox(height: 20),

              // Soyad
              TextFormField(
                controller: _soyadController,
                decoration: InputDecoration(
                  labelText: "Soyad",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? "Soyad alanı boş olamaz" : null,
              ),
              SizedBox(height: 20),

              // Baba Adı
              TextFormField(
                controller: _babaAdiController,
                decoration: InputDecoration(
                  labelText: "Baba Adı",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? "Baba Adı alanı boş olamaz" : null,
              ),
              SizedBox(height: 20),

              // Doğum Yeri
              TextFormField(
                controller: _dogumYeriController,
                decoration: InputDecoration(
                  labelText: "Doğum Yeri",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? " Doğum Yeri alanı boş olamaz" : null,
              ),
              SizedBox(height: 20),

              // Doğum Tarihi
              GestureDetector(
                onTap: () => _selectDate(context),
                child: AbsorbPointer(
                  child: TextFormField(
                    decoration: InputDecoration(
                      labelText: _dogumTarihi == null
                          ? "Doğum Tarihi"
                          : "Seçilen Tarih: ${_dogumTarihi!.toLocal().toString().split(" ")[0]}",
                      border: OutlineInputBorder(),
                    ),
                    validator: (_) =>
                        _dogumTarihi == null ? "Doğum tarihi seçin" : null,
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Cinsiyet
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: "Cinsiyet",
                  border: OutlineInputBorder(),
                ),
                value: _cinsiyet,
                items: [
                  DropdownMenuItem(child: Text("Erkek"), value: "E"),
                  DropdownMenuItem(child: Text("Kadın"), value: "K"),
                ],
                onChanged: (value) {
                  setState(() {
                    _cinsiyet = value;
                  });
                },
                validator: (value) =>
                    value == null ? "Cinsiyet seçin" : null,
              ),
              SizedBox(height: 20),

              // Tel No
              TextFormField(
                controller: _telNoController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: "Telefon No",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? "Tel No boş olamaz" : null,
              ),
              SizedBox(height: 20),

              // Adres
              TextFormField(
                controller: _adresController,
                decoration: InputDecoration(
                  labelText: "Adres",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? "Adres alanı boş olamaz" : null,
              ),
              SizedBox(height: 20),

              // İl
              TextFormField(
                controller: _ilController,
                decoration: InputDecoration(
                  labelText: "İl",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? "İl alanı boş olamaz" : null,
              ),
              SizedBox(height: 20),

              // İlçe
              TextFormField(
                controller: _ilceController,
                decoration: InputDecoration(
                  labelText: "İlçe",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? "İlçe alanı boş olamaz" : null,
              ),
              SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                onPressed: _registerPatient,
                label: Text(
                "Kaydet",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                icon: Icon(Icons.save_as_outlined, color: Colors.white),
                style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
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
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test_app/edit_page.dart' show EditPage;
import 'package:flutter_test_app/protokol_page.dart' show ProtokolPage;
import 'package:http/http.dart' as http;
import 'dart:convert';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _tcController = TextEditingController();

  Future<void> _searchPatient() async {
    print("Searching...");
    final tcNo = _tcController.text;
    final url = 'http://192.168.1.101/flutter_api/search_patient.php?tc_no=$tcNo';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          final patient = data[0];
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text("Hasta Bilgileri"),
              content: Text(
                "Ad: ${patient['AD']}\n"
                "Soyad: ${patient['SOY_AD']}\n"
                "TC: ${patient['TC_NO']}\n"
                "Baba Adı: ${patient['BABA_ADI']}\n"
                "Doğum Yeri: ${patient['DOGUM_YERI']}\n"
                "Doğum Tarihi: ${patient['DOGUM_TARIHI']}\n"
                "Cinsiyet: ${patient['CINSIYET']}\n"
                "Telefon: ${patient['TEL_NO']}\n"
                "Adres: ${patient['ADRES']}\n"
                "İl: ${patient['IL']}\n"
                "İlçe: ${patient['ILCE']}",
              ),
              actions: [
                Row(
  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  children: [
    TextButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProtokolPage(tcNo: patient['TC_NO']),
      ),
    );
  },
  child: Text(
    "Protokol Aç",
    style: TextStyle(color: Colors.green),
  ),
),
    TextButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EditPage(patient: patient),
          ),
          ).then((updated) {
  if (updated == true) {
    _searchPatient(); // Re-fetch patient data if edited
  }
}
        );
      },
      child: Text(
        "Düzenle",
        style: TextStyle(color: Colors.blue),
      ),
    ),
    TextButton(
      onPressed: () {
        Navigator.pop(context); // This is your "Kapat" button
      },
      child: Text(
        "Kapat",
        style: TextStyle(color: Colors.red),
      ),
    ),
  ],
)

              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Hasta bulunamadı.")),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Sunucu hatası: ${response.statusCode}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Hata oluştu: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        backgroundColor: Colors.amberAccent,
        title: const Text('Hasta Arama'),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 50),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: TextFormField(
                      controller: _tcController,
                      keyboardType: TextInputType.number,
                      maxLength: 11,
                      decoration: const InputDecoration(
                        labelText: 'Hastanın TC\'si',
                        hintText: 'Hastanın TC\'sini giriniz',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        return value!.isEmpty ? 'TC giriniz!' : null;
                      },
                    ),
                  ),
                  const SizedBox(height: 30),
                  Padding(
  padding: const EdgeInsets.symmetric(horizontal: 20),
  child: SizedBox(
    width: double.infinity,
    height: 50,
    child: ElevatedButton.icon(
      onPressed: () {
        if (_formKey.currentState!.validate()) {
          _searchPatient();
        }
      },
      icon: Icon(Icons.search, color: Colors.white),
      label: Text(
        "Hasta Ara",
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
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
),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

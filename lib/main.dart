import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'บันทึกข้อมูลขนม'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _snackNameCtrl = TextEditingController();
  final _snackPriceCtrl = TextEditingController();
  final _snackTypeCtrl = TextEditingController();

  void addSnack() async {
    if (_snackNameCtrl.text.isEmpty) return;

    try {
      await FirebaseFirestore.instance.collection("snacks").add({
        "snackName": _snackNameCtrl.text,
        "snackType": _snackTypeCtrl.text,
        "snackPrice": _snackPriceCtrl.text,
        "createdAt": Timestamp.now(), // เพิ่มเวลาเพื่อให้เรียงลำดับได้
      });

      _snackNameCtrl.clear();
      _snackTypeCtrl.clear();
      _snackPriceCtrl.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('บันทึกข้อมูลสำเร็จ!')),
      );
    } catch (e) {
      print("error : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
        elevation: 2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // ส่วนกล่องกรอกข้อมูล (Input Section)
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _snackNameCtrl,
                      decoration: const InputDecoration(
                        labelText: "ชื่อขนม",
                        prefixIcon: Icon(Icons.fastfood),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _snackTypeCtrl,
                            decoration: const InputDecoration(
                              labelText: "ประเภท",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _snackPriceCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "ราคา (บาท)",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: ElevatedButton.icon(
                        onPressed: addSnack,
                        icon: const Icon(Icons.save),
                        label: const Text("บันทึกข้อมูล", style: TextStyle(fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Divider(),
            const Text("รายการขนมทั้งหมด", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            Expanded(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance.collection("snacks").snapshots(),
                builder: (context, snapshot) {
                  // 2. ตรวจสอบว่าโหลดข้อมูลเสร็จหรือยัง
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                  final docs = snapshot.data!.docs;

                  // 3. แสดงผลแบบตาราง (Grid)
                  return GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, // แสดง 2 คอลัมน์
                    ),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final s = docs[index].data();

                      return Card(
                        child: ListTile(
                          title: Text(s["snackName"] ?? ""),
                          subtitle: Text("${s["snackType"]} \n${s["snackPrice"]} บาท"),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => SnackDetailPage(snack: s)),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}

class SnackDetailPage extends StatelessWidget {
  final Map<String, dynamic> snack;
  const SnackDetailPage({super.key, required this.snack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("รายละเอียดขนม")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              child: Icon(Icons.fastfood, size: 50),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.label),
              title: const Text("ชื่อขนม"),
              subtitle: Text(snack['snackName'] ?? "-", style: const TextStyle(fontSize: 20)),
            ),
            ListTile(
              leading: const Icon(Icons.category),
              title: const Text("ประเภท"),
              subtitle: Text(snack['snackType'] ?? "-", style: const TextStyle(fontSize: 20)),
            ),
            ListTile(
              leading: const Icon(Icons.attach_money),
              title: const Text("ราคา"),
              subtitle: Text("${snack['snackPrice']} บาท", style: const TextStyle(fontSize: 20, color: Colors.green)),
            ),
          ],
        ),
      ),
    );
  }
}

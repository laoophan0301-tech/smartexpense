
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:intl/intl.dart';

final supabase = Supabase.instance.client;
final money = NumberFormat('#,##0.00', 'en_US');

const primaryColor = Color(0xFF6741A5);
const backgroundColor = Color(0xFFF5F3FA);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://gitbnemrhvjgtvojlprv.supabase.co',
    publishableKey: 'sb_publishable_4BJoEyiiaR63vX8ZaTPD0g_NMd1VnJ_',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Expense',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
        ),
        scaffoldBackgroundColor: backgroundColor,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

Widget appLogo({double size = 75}) {
  return Image.asset(
    'assets/images/app_icon.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    errorBuilder: (_, __, ___) => Icon(
      Icons.account_balance_wallet,
      size: size,
      color: primaryColor,
    ),
  );
}

void message(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(text),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

double amountOf(Map<String, dynamic> r) {
  return num.tryParse('${r['amount']}')?.toDouble() ?? 0;
}

// ---------------- AUTH GATE ----------------

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (supabase.auth.currentUser != null) {
          return const HomePage();
        }
        return const LoginPage();
      },
    );
  }
}

// ---------------- LOGIN ----------------

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();

  bool register = false;
  bool loading = false;
  bool hidePassword = true;

  Future<void> submit() async {
    if (email.text.trim().isEmpty || password.text.length < 6) {
      message(context, 'กรอกอีเมลและรหัสผ่านอย่างน้อย 6 ตัวอักษร');
      return;
    }

    setState(() => loading = true);

    try {
      if (register) {
        await supabase.auth.signUp(
          email: email.text.trim(),
          password: password.text,
        );

        if (mounted) {
          message(context, 'สมัครสมาชิกสำเร็จ กรุณาเข้าสู่ระบบ');
          setState(() => register = false);
        }
      } else {
        await supabase.auth.signInWithPassword(
          email: email.text.trim(),
          password: password.text,
        );
      }
    } on AuthException catch (e) {
      if (mounted) message(context, e.message);
    } catch (e) {
      if (mounted) message(context, 'เกิดข้อผิดพลาด: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFEDE7F6),
              Color(0xFFF8F6FC),
              Colors.white,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  children: [
                    appLogo(size: 105),
                    const SizedBox(height: 12),
                    const Text(
                      'Smart Expense',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    const Text('แอปบันทึกรายรับ-รายจ่ายอัจฉริยะ'),
                    const SizedBox(height: 28),
                    TextField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'อีเมล',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: password,
                      obscureText: hidePassword,
                      decoration: InputDecoration(
                        labelText: 'รหัสผ่าน (อย่างน้อย 6 ตัว)',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            hidePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() => hidePassword = !hidePassword);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton(
                        onPressed: loading ? null : submit,
                        child: loading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Text(register ? 'สมัครสมาชิก' : 'เข้าสู่ระบบ'),
                      ),
                    ),
                    TextButton(
                      onPressed: loading
                          ? null
                          : () => setState(() => register = !register),
                      child: Text(
                        register
                            ? 'มีบัญชีแล้ว? เข้าสู่ระบบ'
                            : 'ยังไม่มีบัญชี? สมัครสมาชิก',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- HOME ----------------

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, dynamic>> records = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadRecords();
  }

  Future<void> loadRecords() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final data = await supabase
          .from('transactions')
          .select()
          .eq('user_id', user.id)
          .order('transaction_date', ascending: false);

      if (mounted) {
        setState(() {
          records = List<Map<String, dynamic>>.from(data);
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => loading = false);
        message(context, 'โหลดข้อมูลไม่สำเร็จ: $e');
      }
    }
  }

  double get income => records
      .where((r) => r['type'] == 'income')
      .fold(0.0, (sum, r) => sum + amountOf(r));

  double get expense => records
      .where((r) => r['type'] == 'expense')
      .fold(0.0, (sum, r) => sum + amountOf(r));

  Future<void> openPage(Widget page) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );

    await loadRecords();

    if (result == true && mounted) {
      message(context, 'ดำเนินการสำเร็จ');
    }
  }

  Future<void> editRecord(Map<String, dynamic> record) async {
    if (record['id'] == null) {
      message(context, 'ไม่พบรหัสรายการ กรุณาตรวจสอบคอลัมน์ id');
      return;
    }

    await openPage(AddPage(record: record));
  }

  Future<void> deleteRecord(Map<String, dynamic> record) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ยืนยันการลบ'),
        content: Text('ต้องการลบ "${record['description']}" หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ลบรายการ'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception('กรุณาเข้าสู่ระบบก่อน');
      if (record['id'] == null) {
        throw Exception('ไม่พบรหัสรายการ id');
      }

      await supabase
          .from('transactions')
          .delete()
          .eq('id', record['id'])
          .eq('user_id', user.id);

      await loadRecords();

      if (mounted) message(context, 'ลบรายการสำเร็จ');
    } catch (e) {
      if (mounted) message(context, 'ลบไม่สำเร็จ: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final balance = income - expense;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: appLogo(size: 36),
            ),
            const SizedBox(width: 10),
            const Text(
              'Smart Expense',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'ออกจากระบบ',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await supabase.auth.signOut();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadRecords,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'สวัสดี 👋',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const Text('ยินดีต้อนรับสู่แอปบันทึกรายรับ-รายจ่าย'),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6741A5), Color(0xFF9575CD)],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ยอดเงินคงเหลือ',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '฿ ${money.format(balance)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'ยอดรวมรายรับหักรายจ่าย',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: summaryCard(
                    'รายรับ',
                    income,
                    Colors.green,
                    Icons.arrow_downward,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: summaryCard(
                    'รายจ่าย',
                    expense,
                    Colors.red,
                    Icons.arrow_upward,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            const Text(
              'เมนูหลัก',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            menu(
              Icons.add_circle,
              'เพิ่มรายการรายรับ-รายจ่าย',
              primaryColor,
              () => openPage(const AddPage()),
            ),
            menu(
              Icons.mic,
              'บันทึกข้อมูลด้วยเสียง',
              Colors.blue,
              () => openPage(const VoicePage()),
            ),
            menu(
              Icons.document_scanner,
              'สแกนสลิปโอนเงิน',
              Colors.orange,
              () => openPage(const ScanPage()),
            ),
            menu(
              Icons.bar_chart,
              'สรุปรายรับ-รายจ่าย',
              Colors.teal,
              () => openPage(const SummaryPage()),
            ),
            const SizedBox(height: 20),
            const Text(
              'รายการล่าสุด',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            if (loading)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (records.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: Text('ยังไม่มีรายการ')),
              )
            else
              ...records.take(5).map(
                (r) => transactionCard(
                  r,
                  onEdit: () => editRecord(r),
                  onDelete: () => deleteRecord(r),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget summaryCard(
    String title,
    double amount,
    Color color,
    IconData icon,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 27),
            const SizedBox(height: 8),
            Text(title),
            const SizedBox(height: 4),
            Text(
              '฿ ${money.format(amount)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 17,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget menu(
    IconData icon,
    String title,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

// ---------------- TRANSACTION CARD ----------------

Widget transactionCard(
  Map<String, dynamic> record, {
  required VoidCallback onEdit,
  required VoidCallback onDelete,
}) {
  final isIncome = record['type'] == 'income';

  return Card(
    child: ListTile(
      leading: CircleAvatar(
        backgroundColor: isIncome
            ? Colors.green.withValues(alpha: 0.12)
            : Colors.red.withValues(alpha: 0.12),
        child: Icon(
          isIncome ? Icons.arrow_downward : Icons.arrow_upward,
          color: isIncome ? Colors.green : Colors.red,
        ),
      ),
      title: Text('${record['description'] ?? 'ไม่มีรายละเอียด'}'),
      subtitle: Text(
        '${record['transaction_date'] ?? ''} • ${record['category'] ?? 'อื่น ๆ'}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${isIncome ? '+' : '-'}฿${money.format(amountOf(record))}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isIncome ? Colors.green : Colors.red,
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'จัดการรายการ',
            onSelected: (value) {
              if (value == 'edit') onEdit();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, color: primaryColor),
                    SizedBox(width: 8),
                    Text('แก้ไข'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('ลบรายการ'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

// ---------------- ADD / EDIT TRANSACTION ----------------

class AddPage extends StatefulWidget {
  final String? initialText;
  final String? initialType;
  final String? initialAmount;
  final Map<String, dynamic>? record;

  const AddPage({
    super.key,
    this.initialText,
    this.initialType,
    this.initialAmount,
    this.record,
  });

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  final amount = TextEditingController();
  final description = TextEditingController();
  final note = TextEditingController();

  String type = 'expense';
  String category = 'อื่น ๆ';
  bool saving = false;

  final categories = [
    'อาหาร',
    'เดินทาง',
    'ช้อปปิ้ง',
    'เงินเดือน',
    'ขายสินค้า',
    'บิล/ค่าน้ำค่าไฟ',
    'อื่น ๆ',
  ];

  bool get isEditing => widget.record != null;

  @override
  void initState() {
    super.initState();

    final r = widget.record;

    amount.text =
        r?['amount']?.toString() ?? widget.initialAmount ?? '';

    description.text =
        r?['description']?.toString() ?? widget.initialText ?? '';

    note.text = r?['note']?.toString() ?? '';

    type = r?['type']?.toString() ?? widget.initialType ?? 'expense';

    final savedCategory = r?['category']?.toString() ?? 'อื่น ๆ';

    category = categories.contains(savedCategory)
        ? savedCategory
        : 'อื่น ๆ';
  }

  Future<void> save() async {
    final value = double.tryParse(amount.text.replaceAll(',', ''));

    if (value == null ||
        value <= 0 ||
        description.text.trim().isEmpty) {
      message(context, 'กรุณากรอกจำนวนเงินและรายละเอียดให้ถูกต้อง');
      return;
    }

    setState(() => saving = true);

    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception('กรุณาเข้าสู่ระบบก่อน');

      final data = {
        'type': type,
        'amount': value,
        'description': description.text.trim(),
        'category': category,
        'note': note.text.trim(),
      };

      if (isEditing) {
        final id = widget.record!['id'];

        if (id == null) {
          throw Exception('ไม่พบรหัสรายการ id');
        }

        await supabase
            .from('transactions')
            .update(data)
            .eq('id', id)
            .eq('user_id', user.id);
      } else {
        await supabase.from('transactions').insert({
          ...data,
          'user_id': user.id,
          'transaction_date':
              DateFormat('yyyy-MM-dd').format(DateTime.now()),
        });
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        message(
          context,
          '${isEditing ? 'แก้ไข' : 'บันทึก'}ไม่สำเร็จ: $e',
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void dispose() {
    amount.dispose();
    description.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'แก้ไขรายการ' : 'เพิ่มรายการ'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'income',
                label: Text('รายรับ'),
                icon: Icon(Icons.add),
              ),
              ButtonSegment(
                value: 'expense',
                label: Text('รายจ่าย'),
                icon: Icon(Icons.remove),
              ),
            ],
            selected: {type},
            onSelectionChanged: (v) {
              setState(() => type = v.first);
            },
          ),
          const SizedBox(height: 18),
          TextField(
            controller: amount,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'จำนวนเงิน (บาท)',
              prefixIcon: Icon(Icons.payments),
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: description,
            decoration: const InputDecoration(
              labelText: 'รายละเอียดรายการ',
              prefixIcon: Icon(Icons.edit),
            ),
          ),
          const SizedBox(height: 15),
          DropdownButtonFormField<String>(
            initialValue: category,
            decoration: const InputDecoration(labelText: 'หมวดหมู่'),
            items: categories
                .map((c) => DropdownMenuItem(
                      value: c,
                      child: Text(c),
                    ))
                .toList(),
            onChanged: (v) {
              setState(() => category = v ?? 'อื่น ๆ');
            },
          ),
          const SizedBox(height: 15),
          TextField(
            controller: note,
            decoration: const InputDecoration(
              labelText: 'หมายเหตุ (ไม่บังคับ)',
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: saving ? null : save,
              icon: const Icon(Icons.save),
              label: Text(
                saving
                    ? 'กำลังบันทึก...'
                    : isEditing
                        ? 'บันทึกการแก้ไข'
                        : 'บันทึกรายการ',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- VOICE ----------------

class VoicePage extends StatefulWidget {
  const VoicePage({super.key});

  @override
  State<VoicePage> createState() => _VoicePageState();
}

class _VoicePageState extends State<VoicePage> {
  final speech = stt.SpeechToText();
  final text = TextEditingController();

  bool listening = false;
  String status = 'กดปุ่มไมโครโฟนแล้วพูด เช่น รายจ่าย 50 บาท ค่าอาหาร';

  Future<void> startListening() async {
    final available = await speech.initialize(
      onStatus: (s) {
        if (mounted) {
          setState(() => listening = s == 'listening');
        }
      },
      onError: (e) {
        if (mounted) {
          setState(() => status = 'ไมโครโฟนมีปัญหา: ${e.errorMsg}');
        }
      },
    );

    if (!available) {
      if (mounted) {
        setState(() {
          status = 'ไม่สามารถใช้งานไมโครโฟนได้ กรุณาตรวจสอบสิทธิ์';
        });
      }
      return;
    }

    setState(() {
      listening = true;
      status = 'กำลังฟัง... กรุณาพูดภาษาไทย';
    });

    await speech.listen(
      listenOptions: stt.SpeechListenOptions(localeId: 'th_TH'),
      onResult: (result) {
        if (mounted) {
          text.text = result.recognizedWords;
          setState(() {});
        }
      },
    );
  }

  void prepareRecord() {
    final spoken = text.text.trim();

    if (spoken.isEmpty) {
      message(context, 'กรุณาพูดหรือพิมพ์ข้อความก่อน');
      return;
    }

    final amountMatch =
        RegExp(r'(\d+(?:\.\d+)?)').firstMatch(spoken);

    if (amountMatch == null) {
      message(context, 'ไม่พบจำนวนเงิน กรุณาเพิ่มจำนวนเงินในข้อความ');
      return;
    }

    final value = amountMatch.group(1)!;

    final type = spoken.contains('รายรับ') ||
            spoken.contains('ได้เงิน') ||
            spoken.contains('รับเงิน')
        ? 'income'
        : 'expense';

    final description = spoken
        .replaceAll(RegExp(r'\d+(?:\.\d+)?'), '')
        .replaceAll('รายจ่าย', '')
        .replaceAll('รายรับ', '')
        .replaceAll('บาท', '')
        .trim();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddPage(
          initialText:
              description.isEmpty ? 'รายการจากเสียง' : description,
          initialType: type,
          initialAmount: value,
        ),
      ),
    );
  }

  @override
  void dispose() {
    speech.stop();
    text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('บันทึกด้วยเสียง')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Icon(Icons.mic, size: 90, color: Colors.blue),
            const SizedBox(height: 15),
            Text(status, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: listening
                  ? () async {
                      await speech.stop();
                      setState(() => listening = false);
                    }
                  : startListening,
              icon: Icon(listening ? Icons.stop : Icons.mic),
              label: Text(listening ? 'หยุดฟัง' : 'เริ่มพูด'),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: text,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'ข้อความที่ระบบฟังได้ (แก้ไขได้)',
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: prepareRecord,
                child: const Text('ตรวจสอบและบันทึก'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- SLIP OCR ----------------

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final picker = ImagePicker();
  final description = TextEditingController(text: 'รายการจากสลิป');
  final amount = TextEditingController();

  String extractedText = '';
  bool scanning = false;

  Future<void> scan(ImageSource source) async {
    try {
      final image = await picker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (image == null) return;

      setState(() => scanning = true);

      final recognizer = TextRecognizer(
        script: TextRecognitionScript.latin,
      );

      try {
        final result = await recognizer.processImage(
          InputImage.fromFilePath(image.path),
        );

        extractedText = result.text;

        final matches = RegExp(
          r'(?:฿|THB|บาท)?\s*([0-9,]+\.\d{2})',
          caseSensitive: false,
        ).allMatches(extractedText).toList();

        if (matches.isNotEmpty) {
          amount.text = matches.last.group(1)!.replaceAll(',', '');
        } else {
          final numbers = RegExp(
            r'\b\d{1,6}(?:,\d{3})*(?:\.\d{2})?\b',
          ).allMatches(extractedText).toList();

          if (numbers.isNotEmpty) {
            amount.text =
                numbers.last.group(0)!.replaceAll(',', '');
          }
        }
      } finally {
        await recognizer.close();
      }
    } catch (e) {
      if (mounted) message(context, 'อ่านสลิปไม่สำเร็จ: $e');
    } finally {
      if (mounted) setState(() => scanning = false);
    }
  }

  void continueToSave() {
    if (amount.text.trim().isEmpty) {
      message(context, 'ไม่พบจำนวนเงิน กรุณากรอกจำนวนเงินเอง');
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddPage(
          initialText: description.text,
          initialAmount: amount.text,
          initialType: 'expense',
        ),
      ),
    );
  }

  @override
  void dispose() {
    description.dispose();
    amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('สแกนสลิปโอนเงิน')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(
            Icons.document_scanner,
            size: 85,
            color: Colors.orange,
          ),
          const SizedBox(height: 10),
          const Text(
            'เลือกรูปสลิปเพื่ออ่านข้อความและค้นหาจำนวนเงิน',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: scanning
                      ? null
                      : () => scan(ImageSource.gallery),
                  icon: const Icon(Icons.photo),
                  label: const Text('เลือกรูปภาพ'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: scanning
                      ? null
                      : () => scan(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('ถ่ายภาพ'),
                ),
              ),
            ],
          ),
          if (scanning)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            ),
          const SizedBox(height: 20),
          TextField(
            controller: amount,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'จำนวนเงินที่อ่านได้ (แก้ไขได้)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: description,
            decoration: const InputDecoration(labelText: 'รายละเอียด'),
          ),
          const SizedBox(height: 15),
          if (extractedText.isNotEmpty) ...[
            const Text(
              'ข้อความที่อ่านได้จากสลิป',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SelectableText(extractedText),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: scanning ? null : continueToSave,
            icon: const Icon(Icons.arrow_forward),
            label: const Text('ตรวจสอบและบันทึกรายการ'),
          ),
        ],
      ),
    );
  }
}

// ---------------- MONTHLY SUMMARY ----------------

class SummaryPage extends StatefulWidget {
  const SummaryPage({super.key});

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  List<Map<String, dynamic>> records = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    if (mounted) setState(() => loading = true);

    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception('กรุณาเข้าสู่ระบบก่อน');

      final now = DateTime.now();

      final start = DateFormat('yyyy-MM-dd').format(
        DateTime(now.year, now.month, 1),
      );

      final end = DateFormat('yyyy-MM-dd').format(
        DateTime(now.year, now.month + 1, 0),
      );

      final data = await supabase
          .from('transactions')
          .select()
          .eq('user_id', user.id)
          .gte('transaction_date', start)
          .lte('transaction_date', end)
          .order('transaction_date', ascending: false);

      if (mounted) {
        setState(() {
          records = List<Map<String, dynamic>>.from(data);
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => loading = false);
        message(context, 'โหลดสรุปไม่สำเร็จ: $e');
      }
    }
  }

  double total(String type) => records
      .where((r) => r['type'] == type)
      .fold(0.0, (s, r) => s + amountOf(r));

  Future<void> editRecord(Map<String, dynamic> record) async {
    if (record['id'] == null) {
      message(context, 'ไม่พบรหัสรายการ กรุณาตรวจสอบคอลัมน์ id');
      return;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddPage(record: record),
      ),
    );

    await load();

    if (result == true && mounted) {
      message(context, 'แก้ไขรายการสำเร็จ');
    }
  }

  Future<void> deleteRecord(Map<String, dynamic> record) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ยืนยันการลบ'),
        content: Text('ต้องการลบ "${record['description']}" หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ลบรายการ'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception('กรุณาเข้าสู่ระบบก่อน');
      if (record['id'] == null) {
        throw Exception('ไม่พบรหัสรายการ id');
      }

      await supabase
          .from('transactions')
          .delete()
          .eq('id', record['id'])
          .eq('user_id', user.id);

      await load();

      if (mounted) message(context, 'ลบรายการสำเร็จ');
    } catch (e) {
      if (mounted) message(context, 'ลบไม่สำเร็จ: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final inc = total('income');
    final exp = total('expense');

    return Scaffold(
      appBar: AppBar(title: const Text('สรุปรายรับ-รายจ่าย')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: load,
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  Text(
                    'ประจำเดือน ${DateFormat('MM/yyyy').format(DateTime.now())}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 15),
                  summaryTile('รายรับทั้งหมด', inc, Colors.green),
                  summaryTile('รายจ่ายทั้งหมด', exp, Colors.red),
                  summaryTile('คงเหลือ', inc - exp, primaryColor),
                  const SizedBox(height: 20),
                  const Text(
                    'รายการในเดือนนี้',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (records.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('ยังไม่มีรายการในเดือนนี้'),
                    ),
                  ...records.map(
                    (r) => transactionCard(
                      r,
                      onEdit: () => editRecord(r),
                      onDelete: () => deleteRecord(r),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget summaryTile(String title, double value, Color color) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Text(
          '฿ ${money.format(value)}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: color,
          ),
        ),
      ),
    );
  }
}

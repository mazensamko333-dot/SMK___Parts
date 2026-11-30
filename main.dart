import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'dart:ui' as ui;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // تفعيل التخزين المحلي للعمل بدون إنترنت والمزامنة تلقائياً
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  runApp(const AlKaleejGsmApp());
}

class AlKaleejGsmApp extends StatelessWidget {
  const AlKaleejGsmApp({super.key});

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFD4AF37);
    const darkGold = Color(0xFF9A7B1C);

    return MaterialApp(
      title: 'AL kaleej GSM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          primary: gold,
          secondary: darkGold,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0.5,
          centerTitle: true,
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: ui.TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFD4AF37);
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 130,
                height: 130,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: gold, width: 2),
                ),
                child: Image.asset(
                  'logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.phone_android,
                    size: 72,
                    color: gold,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'AL kaleej GSM',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Developed by Mazen Samko',
                style: TextStyle(
                  fontSize: 15,
                  color: Color(0xFF9A7B1C),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _statusFilter = 'الكل';
  String _deviceFilter = 'الكل';
  String _colorFilter = 'الكل';

  CollectionReference> get _itemsRef =>
      FirebaseFirestore.instance.collection('inventory_items');

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<int> _generateUniqueItemNumber() async {
    final snapshot = await _itemsRef.get();
    int maxCode = 1000;
    for (final doc in snapshot.docs) {
      final raw = doc.data()['itemCode'];
      final code = raw is int ? raw : int.tryParse(raw.toString()) ?? 0;
      if (code > maxCode) {
        maxCode = code;
      }
    }
    return maxCode + 1;
  }

  Future<void> _openAddItemDialog() async {
    final deviceCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    final colorCtrl = TextEditingController();
    final buyCtrl = TextEditingController();
    final sellCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool saving = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 18,
                right: 18,
                top: 18,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'إضافة قطعة جديدة',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _field(deviceCtrl, 'نوع الجهاز (مثال: Samsung / iPhone / Redmi)', required: true),
                      const SizedBox(height: 10),
                      _field(modelCtrl, 'الموديل أو القطعة (مثال: A245F شاشة)', required: true),
                      const SizedBox(height: 10),
                      _field(colorCtrl, 'اللون', required: true),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _field(
                              buyCtrl,
                              'سعر الشراء',
                              required: true,
                              isNumber: true,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _field(
                              sellCtrl,
                              'سعر البيع',
                              required: true,
                              isNumber: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _field(notesCtrl, 'ملاحظات (اختياري)', required: false),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD4AF37),
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          textStyle: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: saving
                            ? null
                            : () async {
                                if (!formKey.currentState!.validate()) return;
                                setModalState(() => saving = true);

                                final buyPrice = double.tryParse(buyCtrl.text.trim()) ?? 0;
                                final sellPrice = double.tryParse(sellCtrl.text.trim()) ?? 0;
                                final code = await _generateUniqueItemNumber();
                                final now = DateTime.now();

                                await _itemsRef.add({
                                  'itemCode': code,
                                  'deviceType': deviceCtrl.text.trim(),
                                  'model': modelCtrl.text.trim(),
                                  'color': colorCtrl.text.trim(),
                                  'buyPrice': buyPrice,
                                  'sellPrice': sellPrice,
                                  'notes': notesCtrl.text.trim(),
                                  'status': 'متوفر',
                                  'createdAt': Timestamp.fromDate(now),
                                  'soldAt': null,
                                });

                                if (ctx.mounted) Navigator.pop(ctx);
                              },
                        child: Text(saving ? 'جاري الحفظ...' : 'حفظ القطعة'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label, {
    required bool required,
    bool isNumber = false,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: isNumber
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: required
          ? (val) {
              if (val == null || val.trim().isEmpty) {
                return 'هذا الحقل مطلوب';
              }
              if (isNumber && double.tryParse(val.trim()) == null) {
                return 'أدخل رقماً صحيحاً';
              }
              return null;
            }
          : null,
    );
  }

  Future<void> _markAsSold(String docId) async {
    await _itemsRef.doc(docId).update({
      'status': 'انباع',
      'soldAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  String _formatDate(Timestamp? ts) {
    if (ts == null) return '-';
    return DateFormat('yyyy/MM/dd').format(ts.toDate());
  }

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFD4AF37);
    const darkGold = Color(0xFF9A7B1C);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'AL kaleej GSM',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'الإحصائيات',
            icon: const Icon(Icons.bar_chart, color: darkGold, size: 28),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StatsScreen()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: gold,
        foregroundColor: Colors.black,
        onPressed: _openAddItemDialog,
        child: const Icon(Icons.add, size: 30),
      ),
      body: StreamBuilder<QuerySnapshot>>(
        stream: _itemsRef.orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'تعذر قراءة البيانات: ${snapshot.error}',
                style: const TextStyle(fontSize: 16),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: gold),
            );
          }

          final allDocs = snapshot.data!.docs;
          final now = DateTime.now();

          final deviceTypes = <String>{
            'الكل',
            for (final d in allDocs)
              if ((d.data()['deviceType'] ?? '').toString().trim().isNotEmpty)
                d.data()['deviceType'].toString().trim(),
          }.toList();

          final colors = <String>{
            'الكل',
            for (final d in allDocs)
              if ((d.data()['color'] ?? '').toString().trim().isNotEmpty)
                d.data()['color'].toString().trim(),
          }.toList();

          final staleAvailableCount = allDocs.where((d) {
            final data = d.data();
            if (data['status'] != 'متوفر') return false;
            final createdTs = data['createdAt'] as Timestamp?;
            if (createdTs == null) return false;
            return now.difference(createdTs.toDate()).inDays > 30;
          }).length;

          final filteredDocs = allDocs.where((d) {
            final data = d.data();
            final status = (data['status'] ?? 'متوفر').toString();
            final deviceType = (data['deviceType'] ?? '').toString();
            final model = (data['model'] ?? '').toString();
            final color = (data['color'] ?? '').toString();
            final code = (data['itemCode'] ?? '').toString();

            if (_statusFilter != 'الكل' && status != _statusFilter) return false;
            if (_deviceFilter != 'الكل' && deviceType != _deviceFilter) return false;
            if (_colorFilter != 'الكل' && color != _colorFilter) return false;

            if (_searchQuery.isNotEmpty) {
              final q = _searchQuery.toLowerCase();
              final match = deviceType.toLowerCase().contains(q) ||
                  model.toLowerCase().contains(q) ||
                  color.toLowerCase().contains(q) ||
                  code.toLowerCase().contains(q);
              if (!match) return false;
            }
            return true;
          }).toList();

          return Column(
            children: [
              if (staleAvailableCount > 0)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: gold),
                  ),
                  child: Text(
                    'تنبيه: يوجد $staleAvailableCount قطعة متوفرة مرّ عليها أكثر من 30 يوماً',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(fontSize: 16),
                  onChanged: (val) => setState(() => _searchQuery = val.trim()),
                  decoration: InputDecoration(
                    hintText: 'ابحث بنوع الجهاز، الموديل، اللون أو الرقم...',
                    prefixIcon: const Icon(Icons.search, color: darkGold),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: [
                    _filterDropdown(
                      label: 'الحالة',
                      value: _statusFilter,
                      items: const ['الكل', 'متوفر', 'انباع'],
                      onChanged: (v) => setState(() => _statusFilter = v!),
                    ),
                    const SizedBox(width: 8),
                    _filterDropdown(
                      label: 'الجهاز',
                      value: _deviceFilter,
                      items: deviceTypes,
                      onChanged: (v) => setState(() => _deviceFilter = v!),
                    ),
                    const SizedBox(width: 8),
                    _filterDropdown(
                      label: 'اللون',
                      value: _colorFilter,
                      items: colors,
                      onChanged: (v) => setState(() => _colorFilter = v!),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filteredDocs.isEmpty
                    ? const Center(
                        child: Text(
                          'لا توجد قطع مطابقة',
                          style: TextStyle(fontSize: 18, color: Colors.black54),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 84),
                        itemCount: filteredDocs.length,
                        itemBuilder: (context, index) {
                          final doc = filteredDocs[index];
                          final data = doc.data();
                          final status = (data['status'] ?? 'متوفر').toString();
                          final isSold = status == 'انباع';
                          final buy = (data['buyPrice'] ?? 0).toDouble();
                          final sell = (data['sellPrice'] ?? 0).toDouble();
                          final notes = (data['notes'] ?? '').toString().trim();

                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            color: Colors.white,
                            elevation: 1.5,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: isSold ? Colors.grey.shade300 : gold,
                                width: 1.2,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'رقم #${data['itemCode'] ?? '-'} • ${data['deviceType'] ?? ''}',
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSold
                                              ? Colors.grey.shade200
                                              : const Color(0xFFFFF4CC),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          status,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: isSold ? Colors.black87 : darkGold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'الموديل: ${data['model'] ?? '-'} | اللون: ${data['color'] ?? '-'}',
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'شراء: ${buy.toStringAsFixed(0)} | بيع: ${sell.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    'تاريخ الإدخال: ${_formatDate(data['createdAt'] as Timestamp?)}'
                                    '${isSold ? ' | تاريخ البيع: ${_formatDate(data['soldAt'] as Timestamp?)}' : ''}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  if (notes.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'ملاحظات: $notes',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                  if (!isSold) ...[
                                    const SizedBox(height: 10),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: gold,
                                          foregroundColor: Colors.black,
                                          padding: const EdgeInsets.symmetric(vertical: 10),
                                          textStyle: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        onPressed: () => _markAsSold(doc.id),
                                        child: const Text('بيع'),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  'Developed by Mazen Samko',
                  style: TextStyle(fontSize: 13, color: Colors.black54),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _filterDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final safeValue = items.contains(value) ? value : 'الكل';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: DropdownButton<String>(
        value: safeValue,
        underline: const SizedBox.shrink(),
        items: items
            .map(
              (item) => DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item == 'الكل' ? '$label: الكل' : item,
                  style: const TextStyle(fontSize: 15),
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFD4AF37);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الإحصائيات',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>>(
        stream: FirebaseFirestore.instance.collection('inventory_items').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: gold),
            );
          }

          int availableCount = 0;
          int soldCount = 0;
          double totalBuy = 0;
          double totalSell = 0;
          double totalProfit = 0;

          for (final doc in snapshot.data!.docs) {
            final data = doc.data();
            final status = (data['status'] ?? 'متوفر').toString();
            final buy = (data['buyPrice'] ?? 0).toDouble();
            final sell = (data['sellPrice'] ?? 0).toDouble();

            if (status == 'انباع') {
              soldCount++;
            } else {
              availableCount++;
            }

            totalBuy += buy;
            totalSell += sell;
            totalProfit += (sell - buy);
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _statCard('إجمالي القطع المتوفرة', '$availableCount', gold),
              _statCard('إجمالي القطع المباعة', '$soldCount', Colors.grey.shade300),
              _statCard('مجموع سعر الشراء', totalBuy.toStringAsFixed(0), gold),
              _statCard('مجموع سعر البيع', totalSell.toStringAsFixed(0), gold),
              _statCard('مجموع الربح', totalProfit.toStringAsFixed(0), gold),
            ],
          );
        },
      ),
    );
  }

  Widget _statCard(String title, String value, Color borderColor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: borderColor, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
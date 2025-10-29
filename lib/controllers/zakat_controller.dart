// zakat_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

class ZakatController extends GetxController {
  // ইনপুট (মান)
  var gold = 0.0.obs;
  var silver = 0.0.obs;
  var cash = 0.0.obs;
  var business = 0.0.obs;
  var debt = 0.0.obs;

  // ইনপুট (টেক্সট কন্ট্রোলার)
  final goldTEC = TextEditingController();
  final silverTEC = TextEditingController();
  final cashTEC = TextEditingController();
  final businessTEC = TextEditingController();
  final debtTEC = TextEditingController();

  // স্টেট
  var hasCalculated = false.obs; // নতুন: প্রথমে হাইড

  // আউটপুট
  var zakatAmount = 0.0.obs;
  var history = <Map<String, dynamic>>[].obs;

  final box = GetStorage();

  final NumberFormat bdtFormatter =
      NumberFormat.currency(locale: 'en_IN', symbol: '৳ ', decimalDigits: 2);

  String formatBDT(num amount) => bdtFormatter.format(amount);

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  void calculateZakat() {
    final double totalAssets =
        gold.value + silver.value + cash.value + business.value;
    final double netWealth = totalAssets - debt.value;

    // নিসাব (রূপা স্ট্যান্ডার্ড)
    final double nisab = 595 * 150.0;

    if (netWealth >= nisab) {
      zakatAmount.value = netWealth * 0.025;
    } else {
      zakatAmount.value = 0;
    }

    hasCalculated.value = true; // এখন থেকে রেজাল্ট দেখাবে
    saveToHistory();
  }

  void saveToHistory() {
    final record = {
      'date': DateTime.now().toIso8601String(),
      'gold': gold.value,
      'silver': silver.value,
      'cash': cash.value,
      'business': business.value,
      'debt': debt.value,
      'zakat': zakatAmount.value,
    };
    history.insert(0, record);
    box.write('history', history.toList());
  }

  void loadHistory() {
    final saved = box.read('history');
    if (saved != null && saved is List) {
      final list = List<Map<String, dynamic>>.from(saved);
      history.assignAll(list);
    }
  }

  void deleteHistoryAt(int index) {
    if (index < 0 || index >= history.length) return;
    history.removeAt(index);
    box.write('history', history.toList());
  }

  void clearAllHistory() {
    history.clear();
    box.write('history', history.toList());
  }

  void resetInputs() {
    // মান রিসেট
    gold.value = 0;
    silver.value = 0;
    cash.value = 0;
    business.value = 0;
    debt.value = 0;

    // টেক্সট ক্লিয়ার
    goldTEC.clear();
    silverTEC.clear();
    cashTEC.clear();
    businessTEC.clear();
    debtTEC.clear();
  }

  // চাইলে রেজাল্টও রিসেট করতে পারবেন:
  void resetResult() {
    hasCalculated.value = false;
    zakatAmount.value = 0;
  }

  @override
  void onClose() {
    goldTEC.dispose();
    silverTEC.dispose();
    cashTEC.dispose();
    businessTEC.dispose();
    debtTEC.dispose();
    super.onClose();
  }
}

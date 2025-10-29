import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/zakat_controller.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  String formatDate(String iso) {
    try {
      final dt = DateTime.parse(iso);
      // ইংরেজি ডিজিটেই রাখছি যাতে তোমার চাওয়া ফরম্যাটের সাথে সামঞ্জস্য থাকে
      return DateFormat('dd MMM yyyy, h:mm a').format(dt);
    } catch (_) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ZakatController>();

    return Obx(() {
      if (controller.history.isEmpty) {
        return const Center(
          child: Text(
            "এখনও কোনো হিসাব নেই।",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        );
      }

      return ListView.builder(
        itemCount: controller.history.length,
        itemBuilder: (context, index) {
          final Map<String, dynamic> record = controller.history[index];

          final double zakat = (record['zakat'] is num)
              ? (record['zakat'] as num).toDouble()
              : 0.0;

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: const Icon(Icons.history, color: Colors.blue),
              title: Text(
                "যাকাত: ${controller.formatBDT(zakat)}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              subtitle: Text(
                "তারিখ: ${formatDate(record['date']?.toString() ?? '')}",
                style: const TextStyle(color: Colors.black54),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'ডিলিট',
                    onPressed: () {
                      Get.defaultDialog(
                        title: "নিশ্চিত হবে?",
                        middleText: "এই হিসাবটি মুছে ফেলতে চান?",
                        textCancel: "না",
                        textConfirm: "হ্যাঁ, মুছুন",
                        confirmTextColor: Colors.white,
                        onConfirm: () {
                          controller.deleteHistoryAt(index);
                          Get.back();
                        },
                      );
                    },
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                  ),
                  const Icon(Icons.arrow_forward_ios,
                      size: 16, color: Colors.grey),
                ],
              ),
              onTap: () {
                Get.defaultDialog(
                  title: "যাকাতের বিস্তারিত",
                  titleStyle: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18),
                  content: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            "💰 সোনা: ${controller.formatBDT((record['gold'] as num?)?.toDouble() ?? 0)}"),
                        Text(
                            "💎 রূপা: ${controller.formatBDT((record['silver'] as num?)?.toDouble() ?? 0)}"),
                        Text(
                            "💵 নগদ/ব্যাংক: ${controller.formatBDT((record['cash'] as num?)?.toDouble() ?? 0)}"),
                        Text(
                            "🏪 ব্যবসায়িক সম্পদ: ${controller.formatBDT((record['business'] as num?)?.toDouble() ?? 0)}"),
                        Text(
                            "📉 ঋণ/দায়: ${controller.formatBDT((record['debt'] as num?)?.toDouble() ?? 0)}"),
                        const SizedBox(height: 10),
                        Text(
                          "মোট প্রদেয় যাকাত: ${controller.formatBDT(zakat)}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  confirm: ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent),
                    child: const Text("বন্ধ করুন",
                        style: TextStyle(color: Colors.white)),
                  ),
                );
              },
            ),
          );
        },
      );
    });
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/zakat_controller.dart';
import '../widgets/custom_input.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ZakatController controller = Get.find();
  int _selectedIndex = 0;

  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();
    pages = [
      const _ZakatForm(),
      const HistoryScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("সালাফি যাকাত ক্যালকুলেটর")),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.calculate), label: "ক্যালকুলেটর"),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: "ইতিহাস"),
        ],
      ),
    );
  }
}

class _ZakatForm extends StatelessWidget {
  const _ZakatForm();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ZakatController>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          CustomInput(
            controller: controller.goldTEC,
            label: "সোনা (টাকা)",
            helperText: "সোনার বর্তমান বাজারমূল্য লিখুন (BDT)",
            onChanged: (v) => controller.gold.value = double.tryParse(v) ?? 0,
          ),
          CustomInput(
            controller: controller.silverTEC,
            label: "রূপা (টাকা)",
            helperText: "রূপার বর্তমান বাজারমূল্য লিখুন (BDT)",
            onChanged: (v) => controller.silver.value = double.tryParse(v) ?? 0,
          ),
          CustomInput(
            controller: controller.cashTEC,
            label: "নগদ/ব্যাংক (টাকা)",
            helperText: "হাতে/ব্যাংকে থাকা নগদ টাকার মোট পরিমাণ",
            onChanged: (v) => controller.cash.value = double.tryParse(v) ?? 0,
          ),
          CustomInput(
            controller: controller.businessTEC,
            label: "ব্যবসায়িক সম্পদ (টাকা)",
            helperText: "মজুদ পণ্য, রিসিভেবল ইত্যাদির মূল্য",
            onChanged: (v) =>
                controller.business.value = double.tryParse(v) ?? 0,
          ),
          CustomInput(
            controller: controller.debtTEC,
            label: "ঋণ/দায় (টাকা)",
            helperText: "পরিশোধযোগ্য ঋণ/দায় মোট পরিমাণ",
            onChanged: (v) => controller.debt.value = double.tryParse(v) ?? 0,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              FocusScope.of(context).unfocus();
              controller.calculateZakat(); // হিসাব
              controller.resetInputs(); // ইনপুট ক্লিয়ার
            },
            child: const Text("হিসাব করুন"),
          ),
          const SizedBox(height: 20),
          Obx(() {
            // প্রথমে কিছুই দেখাবো না
            if (!controller.hasCalculated.value) {
              return const SizedBox.shrink();
            }

            // এরপর ক্যালকুলেটেড রেজাল্ট দেখাবো
            if (controller.zakatAmount.value == 0) {
              return const Text(
                "নিসাব পূর্ণ হয়নি — যাকাত প্রযোজ্য নয়",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              );
            } else {
              return Text(
                "প্রদেয় যাকাত: ${controller.formatBDT(controller.zakatAmount.value)}",
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              );
            }
          }),
        ],
      ),
    );
  }
}

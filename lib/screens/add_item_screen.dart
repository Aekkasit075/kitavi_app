import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../widgets/page_header.dart';
import '../widgets/segmented_tabs.dart';
import 'add/add_bulk_form.dart';
import 'add/add_single_form.dart';

/// หน้าเพิ่มวัตถุดิบ: สลับโหมด ทีละรายการ / หลายรายการ
class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(title: 'เพิ่มวัตถุดิบ'),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
              child: SegmentedTabs(
                labels: const ['ทีละรายการ', 'หลายรายการ'],
                index: _tab,
                onChanged: (i) {
                  FocusScope.of(context).unfocus();
                  setState(() => _tab = i);
                },
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: const [AddSingleForm(), AddBulkForm()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/doubts_controller.dart';


class DoubtsView extends StatelessWidget {
  DoubtsView({super.key});

  final DoubtsController controller = Get.put(DoubtsController());

  static const Color navy = Color(0xFF14243A);
  static const Color gold = Color(0xFFC69B4A);
  static const Color background = Color(0xFFF6F7FA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Student Doubts',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          _summary(),
          _filters(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              final items = controller.filteredDoubts;
              if (items.isEmpty) {
                return const Center(
                  child: Text(
                    'No doubts found',
                    style: TextStyle(color: Colors.black54, fontSize: 15),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  // The Firestore stream refreshes automatically.
                  await Future<void>.delayed(
                    const Duration(milliseconds: 300),
                  );
                },
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) =>
                      _doubtCard(context, items[index]),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _summary() {
    return Obx(() {
      final total = controller.doubts.length;
      final solved =
          controller.doubts.where(controller.isSolved).length;
      final pending = total - solved;

      return Container(
        color: navy,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        child: Row(
          children: [
            _statCard('Total', total.toString()),
            const SizedBox(width: 10),
            _statCard('Pending', pending.toString()),
            const SizedBox(width: 10),
            _statCard('Solved', solved.toString()),
          ],
        ),
      );
    });
  }

  Widget _statCard(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                )),
            const SizedBox(height: 3),
            Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _filters() {
    return Obx(() {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Row(
          children: ['All', 'Pending', 'Solved'].map((filter) {
            final selected = controller.selectedFilter.value == filter;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => controller.selectedFilter.value = filter,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: selected ? navy : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected ? navy : const Color(0xFFE2E5EA),
                      ),
                    ),
                    child: Text(
                      filter,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: selected ? Colors.white : navy,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  Widget _doubtCard(BuildContext context, Map<String, dynamic> doubt) {
    final solved = controller.isSolved(doubt);
    final name = (doubt['studentName'] ?? 'Student').toString();
    final className = (doubt['className'] ?? '').toString();
    final stream = (doubt['stream'] ?? '').toString();
    final question = (doubt['doubtText'] ?? '').toString();

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _openDoubtDetails(context, doubt),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE9EBF0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 19,
                  backgroundColor: const Color(0xFFF0E8D8),
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : 'S',
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: navy,
                          )),
                      const SizedBox(height: 2),
                      Text(
                        [className, stream].where((e) => e.isNotEmpty).join(' • '),
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                _statusChip(solved),
              ],
            ),
            const SizedBox(height: 13),
            Text(
              question.isEmpty ? 'Image-based doubt' : question,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF303846),
                height: 1.4,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.phone_outlined, size: 15, color: Colors.black45),
                const SizedBox(width: 5),
                Text(
                  (doubt['mobile'] ?? 'No mobile').toString(),
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
                const Spacer(),
                const Text(
                  'View details',
                  style: TextStyle(
                    color: gold,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 3),
                const Icon(Icons.arrow_forward_ios, size: 11, color: gold),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(bool solved) {
    final color = solved ? const Color(0xFF16845B) : const Color(0xFFB7791F);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        solved ? 'Solved' : 'Pending',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  void _openDoubtDetails(
      BuildContext context,
      Map<String, dynamic> doubt,
      ) {
    controller.replyController.clear();
    controller.selectedReplyImage.value = null;

    Get.bottomSheet(
      _detailsSheet(doubt),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Widget _detailsSheet(Map<String, dynamic> doubt) {
    final questionImage = (doubt['studentImageUrl'] ?? '').toString();
    final answerText = (doubt['adminResponseText'] ?? '').toString();
    final answerImage = (doubt['adminResponseImageUrl'] ?? '').toString();

    return Container(
      constraints: BoxConstraints(
        maxHeight: Get.height * 0.92,
      ),
      padding: EdgeInsets.fromLTRB(
        18,
        12,
        18,
        18 + MediaQuery.of(Get.context!).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Doubt details',
                    style: TextStyle(
                      color: navy,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _statusChip(controller.isSolved(doubt)),
              ],
            ),
            const SizedBox(height: 14),
            _detailLine('Student', doubt['studentName']),
            _detailLine('Mobile', doubt['mobile']),
            _detailLine('Class', doubt['className']),
            _detailLine('Stream', doubt['stream']),
            const SizedBox(height: 16),
            const Text('STUDENT QUESTION',
                style: TextStyle(
                  color: gold,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  letterSpacing: 0.8,
                )),
            const SizedBox(height: 7),
            Text(
              (doubt['doubtText'] ?? '').toString().isEmpty
                  ? 'No text provided.'
                  : doubt['doubtText'].toString(),
              style: const TextStyle(height: 1.45, color: navy),
            ),
            if (questionImage.isNotEmpty) ...[
              const SizedBox(height: 12),
              _networkImage(questionImage),
            ],
            const SizedBox(height: 18),
            const Divider(),
            if (answerText.isNotEmpty || answerImage.isNotEmpty) ...[
              const Text('PREVIOUS TEACHER ANSWER',
                  style: TextStyle(
                    color: gold,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: 0.8,
                  )),
              const SizedBox(height: 7),
              if (answerText.isNotEmpty)
                Text(answerText, style: const TextStyle(height: 1.45)),
              if (answerImage.isNotEmpty) ...[
                const SizedBox(height: 10),
                _networkImage(answerImage),
              ],
              const SizedBox(height: 14),
              const Divider(),
            ],
            const Text(
              'WRITE YOUR ANSWER',
              style: TextStyle(
                color: gold,
                fontWeight: FontWeight.bold,
                fontSize: 11,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 9),
            TextField(
              controller: controller.replyController,
              minLines: 3,
              maxLines: 6,
              decoration: InputDecoration(
                hintText: 'Type the teacher’s answer here...',
                filled: true,
                fillColor: background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Obx(() {
              final file = controller.selectedReplyImage.value;
              if (file == null) {
                return OutlinedButton.icon(
                  onPressed: controller.pickReplyImage,
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('Attach answer image'),
                );
              }
              return Row(
                children: [
                  Expanded(
                    child: Text(
                      file.path.split('/').last,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: controller.removeReplyImage,
                    icon: const Icon(Icons.close),
                  ),
                ],
              );
            }),
            const SizedBox(height: 14),
            Obx(() {
              return SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: controller.isSendingReply.value
                      ? null
                      : () => controller.sendReply(doubt),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: navy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: controller.isSendingReply.value
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Text(
                    'Send answer & mark solved',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              );
            }),
            SizedBox(
              height: 50.h,
            )
          ],
        ),
      ),
    );
  }

  Widget _detailLine(String label, dynamic value) {
    final text = (value ?? '').toString();
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          SizedBox(
            width: 76,
            child: Text(label,
                style: const TextStyle(color: Colors.black54, fontSize: 13)),
          ),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                  color: navy,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                )),
          ),
        ],
      ),
    );
  }

  Widget _networkImage(String url) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            height: 260,
            color: background,
            alignment: Alignment.center,
            child: Image.network(
              url,
              width: double.infinity,
              height: 260,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const SizedBox(
                height: 90,
                child: Center(child: Text('Image could not be loaded')),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: OutlinedButton.icon(
            onPressed: () => _showFullImage(url),
            icon: const Icon(Icons.fullscreen, size: 18),
            label: const Text('View full image'),
            style: OutlinedButton.styleFrom(
              foregroundColor: navy,
              side: const BorderSide(color: gold),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showFullImage(String url) {
    Get.dialog(
      Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  panEnabled: true,
                  scaleEnabled: true,
                  minScale: 0.8,
                  maxScale: 5,
                  child: Center(
                    child: Image.network(
                      url,
                      fit: BoxFit.contain,
                      width: double.infinity,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Text(
                          'Image could not be loaded',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Material(
                  color: Colors.black54,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Close image',
                    onPressed: Get.back,
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }
}

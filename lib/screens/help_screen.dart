// ============================================================
// screens/help_screen.dart
// FAQ, contact support, feedback form
// ============================================================

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/app_constants.dart';
import '../utils/custom_widgets.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final _feedbackController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;

  static const _faqs = [
    _Faq(
      question: 'كيف أطلب مياهاً؟',
      answer:
          'افتح التطبيق، اضغط على "طلب ماء الآن" في الشاشة الرئيسية، حدد الكمية والموقع، ثم اضغط "تأكيد الطلب".',
    ),
    _Faq(
      question: 'كيف أتتبع طلبي؟',
      answer:
          'بعد تأكيد الطلب، اضغط على "تتبع السائق" في القائمة السفلية لمشاهدة موقع السائق على الخريطة.',
    ),
    _Faq(
      question: 'ما طرق الدفع المتاحة؟',
      answer:
          'حالياً يتم الدفع نقداً عند الاستلام. سيتم إضافة الدفع الإلكتروني قريباً.',
    ),
    _Faq(
      question: 'كيف أعدّل طلبي؟',
      answer:
          'يمكنك إلغاء الطلب خلال دقيقتين من إرساله. بعد ذلك يرجى التواصل مع الدعم الفني.',
    ),
    _Faq(
      question: 'ما نطاق التوصيل؟',
      answer: 'نغطي حالياً منطقة تعز وضواحيها. يتم توسيع النطاق تدريجياً.',
    ),
  ];

  Future<void> _callSupport() async {
    final uri = Uri(scheme: 'tel', path: AppStrings.supportPhone);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _emailSupport() async {
    final uri = Uri(
      scheme: 'mailto',
      path: AppStrings.developerEmail,
      queryParameters: {'subject': 'دعم فني - تطبيق سقيا'},
    );
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _submitFeedback() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    // Simulate submission delay — replace with Firestore write
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    setState(() => _submitting = false);
    _feedbackController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('شكراً! تم إرسال ملاحظتك بنجاح.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.help)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // ── Contact actions ──────────────────────────────
          const SectionHeader(title: 'تواصل معنا'),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'اتصل بنا',
                  icon: Icons.phone,
                  onPressed: _callSupport,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: 'البريد',
                  icon: Icons.email_outlined,
                  onPressed: _emailSupport,
                  isOutlined: true,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: 'دردشة',
                  icon: Icons.chat_outlined,
                  onPressed: () => Navigator.pushNamed(context, '/chat'),
                  isOutlined: true,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xl),

          // ── FAQ ───────────────────────────────────────────
          const SectionHeader(title: 'الأسئلة الشائعة'),
          ..._faqs.map((faq) => _FaqTile(faq: faq)),

          const SizedBox(height: AppSpacing.xl),

          // ── Feedback form ────────────────────────────────
          const SectionHeader(title: 'أرسل ملاحظة'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    AppTextField(
                      label: 'اكتب ملاحظتك هنا',
                      controller: _feedbackController,
                      maxLines: 4,
                      validator: (v) =>
                          (v == null || v.trim().length < 10)
                              ? 'يرجى كتابة ملاحظة واضحة (10 أحرف على الأقل)'
                              : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: 'إرسال الملاحظة',
                      onPressed: _submitFeedback,
                      isLoading: _submitting,
                      icon: Icons.send,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _Faq {
  final String question;
  final String answer;
  const _Faq({required this.question, required this.answer});
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.faq});
  final _Faq faq;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ExpansionTile(
        leading: Icon(
          Icons.help_outline,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(
          faq.question,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              0,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Text(
              faq.answer,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

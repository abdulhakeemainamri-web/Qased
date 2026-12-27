import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/data/datasources/local/drafts_local_data_source.dart';
import '../../core/data/di/service_locator.dart';
import '../../core/models/poem_model.dart';
import '../../core/models/poem_source.dart';
import '../../core/models/poetry_match_model.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/services/poetry_match_service.dart';
import '../../core/services/app_logger.dart';
import '../../core/theme/app_semantic_colors.dart';
import 'widgets/original_poem_reference_card.dart';

/// شاشة إنشاء «مجاراة شعرية» — مستقلة عن شاشة إنشاء القصيدة العامة.
///
/// تعرض القصيدة الأساس وشروط المجاراة المختارة، وتحفظ مسودة محلية
/// تلقائيًا (debounce) وقابلة للاستعادة، ولا تنشر قبل تسجيل الدخول.
/// عند النشر تُنشأ قصيدة كاملة عبر `poemsRepository.createPoem` ثم تُربط
/// عبر `PoetryMatchService.linkReply` — الجوابية قصيدة مستقلة بكل شيء.
class PoetryMatchComposerScreen extends StatefulWidget {
  const PoetryMatchComposerScreen({super.key, required this.originalPoem});

  /// القصيدة الأساس — مصدر بيانات موحّد (موديل أو خريطة).
  final PoemSource originalPoem;

  @override
  State<PoetryMatchComposerScreen> createState() =>
      _PoetryMatchComposerScreenState();
}

class _PoetryMatchComposerScreenState extends State<PoetryMatchComposerScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _meterController = TextEditingController();
  final TextEditingController _rhymeController = TextEditingController();
  final TextEditingController _rhymeLetterController = TextEditingController();

  MatchKind _matchKind = MatchKind.weightRhyme;
  String _poemForm = 'classical'; // classical | free | prose
  bool _isPublishing = false;
  bool _restoredOnce = false;

  /// مسودة لكل (مستخدم × قصيدة أساس) — مفتاح ثابت يسمح بالاستعادة التلقائية.
  late final String _draftId = 'match_${widget.originalPoem.id}';

  Timer? _autosaveDebounce;
  bool _autosaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _restoreDraftIfAny());
    _titleController.addListener(_scheduleAutosave);
    _contentController.addListener(_scheduleAutosave);
    _meterController.addListener(_scheduleAutosave);
    _rhymeController.addListener(_scheduleAutosave);
    _rhymeLetterController.addListener(_scheduleAutosave);
  }

  @override
  void dispose() {
    _autosaveDebounce?.cancel();
    _titleController.removeListener(_scheduleAutosave);
    _contentController.removeListener(_scheduleAutosave);
    _meterController.removeListener(_scheduleAutosave);
    _rhymeController.removeListener(_scheduleAutosave);
    _rhymeLetterController.removeListener(_scheduleAutosave);
    _titleController.dispose();
    _contentController.dispose();
    _meterController.dispose();
    _rhymeController.dispose();
    _rhymeLetterController.dispose();
    super.dispose();
  }

  /// حفظ تلقائي بصمت (بدون SnackBars) — 2.5 ثانية بعد آخر كتابة.
  void _scheduleAutosave() {
    _autosaveDebounce?.cancel();
    _autosaveDebounce =
        Timer(const Duration(milliseconds: 2500), () => _saveDraft(silent: true));
  }

  Future<DraftModel?> _currentDraft() async {
    try {
      final drafts = await ServiceLocator.instance.miscRepository
          .watchDrafts()
          .first;
      for (final d in drafts) {
        if (d.id == _draftId) return d;
      }
    } catch (_) {}
    return null;
  }

  MatchDraftPayload _buildPayload() => MatchDraftPayload(
        originalPoemId: widget.originalPoem.id,
        originalAuthorId: widget.originalPoem.toPoemModel().poetId,
        originalTitle: widget.originalPoem.title,
        matchKind: _matchKind,
        meter: _meterController.text.trim(),
        rhyme: _rhymeController.text.trim(),
        rhymeLetter: _rhymeLetterController.text.trim(),
        poemForm: _poemForm,
      );

  Future<void> _saveDraft({bool silent = false}) async {
    if (_autosaving || _isPublishing) return; // لا مسودات أثناء/بعد النشر
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) {
      if (!silent) _showError('يجب تسجيل الدخول أولًا لحفظ المسودة');
      return;
    }
    // لا تحفظ مسودة فارغة تمامًا بعد حذف كل شيء — احذف المسودة الفارغة
    if (_titleController.text.trim().isEmpty &&
        _contentController.text.trim().isEmpty) {
      return;
    }
    setState(() => _autosaving = true);
    try {
      final existing = await _currentDraft();
      final now = DateTime.now();
      final draft = DraftModel(
        id: _draftId,
        userId: user.id,
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        poemType: 'match',
        mediaPath: _buildPayload().encode(),
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );
      await ServiceLocator.instance.miscRepository.saveDraft(draft);
      if (!mounted) return;
      if (!silent) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حفظ مسودة المجاراة محليًا')),
        );
      }
    } catch (e) {
      AppLogger.info('⚠️ Match draft save failed: $e');
      if (!silent && mounted) _showError('فشل حفظ المسودة: $e');
    } finally {
      if (mounted) setState(() => _autosaving = false);
    }
  }

  Future<void> _restoreDraftIfAny() async {
    if (_restoredOnce) return;
    _restoredOnce = true;
    final draft = await _currentDraft();
    if (draft == null || !mounted) return;

    final payload = MatchDraftPayload.decode(draft.mediaPath);
    setState(() {
      _titleController.text = draft.title;
      _contentController.text = draft.content;
      if (payload != null) {
        _matchKind = payload.matchKind;
        _meterController.text = payload.meter ?? '';
        _rhymeController.text = payload.rhyme ?? '';
        _rhymeLetterController.text = payload.rhymeLetter ?? '';
        _poemForm = payload.poemForm ?? 'classical';
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('تمت استعادة مسودة المجاراة'),
        action: SnackBarAction(
          label: 'مسح المسودة',
          onPressed: () async {
            await ServiceLocator.instance.miscRepository.deleteDraft(_draftId);
            if (!mounted) return;
            setState(() {
              _titleController.clear();
              _contentController.clear();
              _meterController.clear();
              _rhymeController.clear();
              _rhymeLetterController.clear();
            });
          },
        ),
      ),
    );
  }

  PoemType _poemTypeForForm() {
    switch (_poemForm) {
      case 'free':
        return PoemType.free;
      case 'prose':
        return PoemType.prose;
      default:
        return PoemType.classical;
    }
  }

  Future<void> _publish() async {
    if (_isPublishing) return; // منع تكرار النشر
    _autosaveDebounce?.cancel(); // لا تُعد إنشاء المسودة بعد مسحها عند النشر
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) {
      _showError('يجب تسجيل الدخول أولًا للنشر');
      return;
    }
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    if (title.isEmpty || content.isEmpty) {
      _showError('العنوان والنص مطلوبان لنشر المجاراة');
      return;
    }

    setState(() => _isPublishing = true);
    try {
      final poemId = const Uuid().v4();
      final original = widget.originalPoem.toPoemModel();
      final poem = PoemModel(
        id: poemId,
        poetId: user.id,
        poetName: user.name,
        poetImage: user.avatar,
        title: title,
        content: content,
        poemType: _poemTypeForForm(),
        tags: const ['مجاراة'],
        createdAt: DateTime.now(),
        likesCount: 0,
        commentsCount: 0,
        sharesCount: 0,
        viewsCount: 0,
        audioUrl: null,
        videoUrl: null,
        images: const [],
      );

      // Local-First: القصيدة تُحفظ على الجهاز أولًا كالمعتاد، والرفع سحابي
      // يتم عبر طابور المزامنة الحالي — لا مسار خاص بالمجاراة.
      await ServiceLocator.instance.poemsRepository.createPoem(poem);

      // الرباط لا يرمي — إن فشل تبقى القصيدة قصيدة عادية وتُسجَّل ملاحظة.
      await PoetryMatchService.instance.linkReply(
        poemId: poemId,
        originalPoemId: original.id,
        originalAuthorId: original.poetId,
        poetId: user.id,
        matchKind: _matchKind,
        meter: _meterController.text.trim(),
        rhyme: _rhymeController.text.trim(),
        rhymeLetter: _rhymeLetterController.text.trim(),
      );

      // نجاح النشر ⇒ مسح مسودة هذه القصيدة الأساس فقط
      try {
        await ServiceLocator.instance.miscRepository.deleteDraft(_draftId);
      } catch (_) {}

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('نُشرت مجاراتك — أصبحت قصيدة مستقلة بكل خصوصياتها')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      AppLogger.info('❌ Match publish failed: $e');
      if (mounted) _showError('تعذر نشر المجاراة: $e');
    } finally {
      if (mounted) setState(() => _isPublishing = false);
    }
  }

  void _showError(String message) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تنبيه'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('حسنًا'),
          ),
        ],
      ),
    );
  }

  void _showPreview() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('معاينة المجاراة'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              OriginalPoemReferenceCard(
                originalPoem: widget.originalPoem,
                style: OriginalPoemReferenceCardStyle.compact,
              ),
              const SizedBox(height: 16),
              Text(
                _titleController.text.trim().isEmpty
                    ? '(عنوان فارغ)'
                    : _titleController.text.trim(),
                style: const TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _contentController.text.trim().isEmpty
                    ? '(محتوى فارغ)'
                    : _contentController.text.trim(),
                style: const TextStyle(fontFamily: 'Amiri', fontSize: 16, height: 2),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final originalPoem = widget.originalPoem;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('مجاراة شعرية'),
          backgroundColor: context.cardSurfaceColor,
          foregroundColor: context.brandTextColor,
          elevation: 0,
          actions: [
            if (_autosaving)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Center(
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
            IconButton(
              tooltip: 'معاينة',
              icon: const Icon(Icons.preview_outlined),
              onPressed: _isPublishing ? null : _showPreview,
            ),
          ],
        ),
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: OriginalPoemReferenceCard(
                      originalPoem: originalPoem,
                      titleOverride: 'مجاراة للقصيدة',
                    ),
                  ),
                  const SizedBox(height: 4),

                  // ── شروط المجاراة المعلنة ───────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _SectionTitle(
                        title: 'نوع المجاراة المعلنة',
                        icon: Icons.rule_folder_outlined),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: MatchKind.values.map((kind) {
                        final selected = _matchKind == kind;
                        return ChoiceChip(
                          label: Text(kind.label),
                          selected: selected,
                          avatar: selected
                              ? const Icon(Icons.check, size: 16)
                              : null,
                          onSelected: _isPublishing
                              ? null
                              : (_) {
                                  setState(() => _matchKind = kind);
                                  _scheduleAutosave();
                                },
                          selectedColor: context.brandContainerColor,
                          labelStyle: TextStyle(
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w400,
                            color: selected
                                ? context.onBrandContainerColor
                                : semantic.textPrimary,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // معلنات اختيارية (لا حكم عَروضيًا آليًا)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: _LabeledField(
                            controller: _meterController,
                            label: 'البحر المعلن',
                            hint: 'مثل: الطويل',
                            enabled: !_isPublishing,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _LabeledField(
                            controller: _rhymeController,
                            label: 'القافية المعلنة',
                            hint: 'مثل: مضمومة على الواو',
                            enabled: !_isPublishing,
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 72,
                          child: _LabeledField(
                            controller: _rhymeLetterController,
                            label: 'الروي',
                            hint: 'ر',
                            enabled: !_isPublishing,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ── شكل القصيدة ──────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _SectionTitle(
                        title: 'شكل قصيدتك',
                        icon: Icons.format_shapes_outlined),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: const [
                        ('classical', 'شعر عمودي'),
                        ('free', 'شعر حر'),
                        ('prose', 'شعر نثري'),
                      ].map((entry) {
                        final (value, label) = entry;
                        final selected = _poemForm == value;
                        return ChoiceChip(
                          label: Text(label),
                          selected: selected,
                          onSelected: _isPublishing
                              ? null
                              : (_) => setState(() => _poemForm = value),
                          selectedColor: context.brandContainerColor,
                          labelStyle: TextStyle(
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w400,
                            color: selected
                                ? context.onBrandContainerColor
                                : semantic.textPrimary,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ── المحرر ───────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: _titleController,
                      enabled: !_isPublishing,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      decoration: InputDecoration(
                        labelText: 'عنوان قصيدتك',
                        hintText: 'اكتب العنوان…',
                        border: const OutlineInputBorder(),
                        filled: true,
                        fillColor: context.cardSurfaceColor,
                      ),
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      height: 280,
                      child: TextField(
                        controller: _contentController,
                        enabled: !_isPublishing,
                        maxLines: null,
                        expands: true,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                        decoration: InputDecoration(
                          labelText: 'نص المجاراة',
                          hintText: 'اكتب هنا نص مجاراتك للقصيدة الأساس…',
                          alignLabelWithHint: true,
                          border: const OutlineInputBorder(),
                          filled: true,
                          fillColor: semantic.poetrySurface,
                        ),
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 18,
                          height: 2.1,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            decoration: BoxDecoration(
              color: context.cardSurfaceColor,
              boxShadow: [context.cardShadow],
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isPublishing ? null : () => _saveDraft(),
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('حفظ مسودة'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.brandTextColor,
                      side: BorderSide(
                          color: context.brandTextColor.withValues(alpha: 0.4)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _isPublishing ? null : _publish,
                    style: FilledButton.styleFrom(
                      backgroundColor: context.brandTextColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: _isPublishing
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              ),
                              SizedBox(width: 10),
                              Text('جارٍ النشر…'),
                            ],
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.publish, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'نشر المجاراة',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: context.brandTextColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: context.brandTextColor,
          ),
        ),
      ],
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.controller,
    required this.label,
    this.hint,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
        isDense: true,
        filled: true,
        fillColor: context.cardSurfaceColor,
      ),
      style: const TextStyle(fontSize: 13),
    );
  }
}

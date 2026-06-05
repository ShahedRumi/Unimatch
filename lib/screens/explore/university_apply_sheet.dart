import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../api/application_api.dart';
import '../../config/api.dart';
import '../../models/file_item.dart';
import '../../models/university.dart';
import '../../storage/secure_store.dart';

class UniversityApplySheet {
  static bool _isOpen = false;

  static Future<void> open(BuildContext context, University u) async {
    // Prevent double-open (one of the biggest causes of Overlay GlobalKey duplication)
    if (_isOpen) return;
    _isOpen = true;

    try {
      const bg = Color(0xFFF5F7FB);

      final me = await SecureStore.getUser();
      if (!context.mounted) return;

      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => _UniversityApplySheetView(
          parentContext: context,
          u: u,
          me: me,
          bg: bg,
        ),
      );
    } finally {
      _isOpen = false;
    }
  }
}

class _UniversityApplySheetView extends StatefulWidget {
  final BuildContext parentContext; // for snackbar after pop
  final University u;
  final dynamic me; // Replace with your actual User model type if you want
  final Color bg;

  const _UniversityApplySheetView({
    required this.parentContext,
    required this.u,
    required this.me,
    required this.bg,
  });

  @override
  State<_UniversityApplySheetView> createState() => _UniversityApplySheetViewState();
}

class _UniversityApplySheetViewState extends State<_UniversityApplySheetView> {
  static const blue = Color(0xFF2563EB);

  late final TextEditingController nameCtrl;
  late final TextEditingController shortCtrl;
  late final TextEditingController ageCtrl;

  late final TextEditingController emailCtrl;
  late final TextEditingController phoneCtrl;
  late final TextEditingController whatsappCtrl;

  late final TextEditingController sscResCtrl;
  late final TextEditingController hscResCtrl;
  late final TextEditingController bscResCtrl;
  late final TextEditingController ieltsCtrl;

  final _ApplyFormData form = _ApplyFormData(
    name: '',
    email: '',
    sscResult: '',
    hscResult: '',
  );

  int? sscYear;
  int? hscYear;

  bool submitting = false;
  bool picking = false; // prevents double file picker overlay
  String? errorText;
  String degree = 'undergraduate';

  @override
  void initState() {
    super.initState();

    final me = widget.me;

    form.name = me?.fullName ?? '';
    form.email = me?.email ?? '';
    form.sscResult = me?.sscResult ?? '';
    form.hscResult = me?.hscResult ?? '';

    nameCtrl = TextEditingController(text: form.name);
    shortCtrl = TextEditingController(text: form.shortDescription ?? '');
    ageCtrl = TextEditingController(text: form.age?.toString() ?? '');

    emailCtrl = TextEditingController(text: form.email ?? '');
    phoneCtrl = TextEditingController(text: form.phone ?? '');
    whatsappCtrl = TextEditingController(text: form.whatsapp ?? '');

    sscResCtrl = TextEditingController(text: form.sscResult ?? '');
    hscResCtrl = TextEditingController(text: form.hscResult ?? '');
    bscResCtrl = TextEditingController(text: form.bachelorResult ?? '');
    ieltsCtrl = TextEditingController(text: form.ieltsScore ?? '');
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    shortCtrl.dispose();
    ageCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    whatsappCtrl.dispose();
    sscResCtrl.dispose();
    hscResCtrl.dispose();
    bscResCtrl.dispose();
    ieltsCtrl.dispose();
    super.dispose();
  }

  Future<void> pickSingleFile({
    required String label,
    required void Function(_PickedFile? f) setFile,
    List<String>? allowedExtensions,
  }) async {
    if (picking || submitting) return;
    setState(() => picking = true);

    try {
      final res = await FilePicker.platform.pickFiles(
        withData: true,
        allowMultiple: false,
        type: allowedExtensions == null ? FileType.any : FileType.custom,
        allowedExtensions: allowedExtensions,
      );

      if (!mounted) return;
      if (res == null || res.files.isEmpty) return;

      final f = res.files.first;
      if (f.bytes == null) {
        setState(() => errorText = '$label: Could not read file bytes.');
        return;
      }

      setState(() {
        errorText = null;
        setFile(
          _PickedFile(
            name: f.name,
            bytes: f.bytes!,
            mimeType: _guessMimeFromName(f.name),
          ),
        );
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => errorText = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (!mounted) return;
      setState(() => picking = false);
    }
  }

  Future<void> pickMultiFiles({
    required String label,
    required void Function(List<_PickedFile> list) setFiles,
    List<String>? allowedExtensions,
  }) async {
    if (picking || submitting) return;
    setState(() => picking = true);

    try {
      final res = await FilePicker.platform.pickFiles(
        withData: true,
        allowMultiple: true,
        type: allowedExtensions == null ? FileType.any : FileType.custom,
        allowedExtensions: allowedExtensions,
      );

      if (!mounted) return;
      if (res == null || res.files.isEmpty) return;

      final list = <_PickedFile>[];
      for (final f in res.files) {
        if (f.bytes == null) continue;
        list.add(
          _PickedFile(
            name: f.name,
            bytes: f.bytes!,
            mimeType: _guessMimeFromName(f.name),
          ),
        );
      }

      setState(() {
        errorText = null;
        setFiles(list);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => errorText = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (!mounted) return;
      setState(() => picking = false);
    }
  }

  void reset() {
    final me = widget.me;

    setState(() {
      degree = 'undergraduate';

      nameCtrl.text = me?.fullName ?? '';
      shortCtrl.clear();
      ageCtrl.clear();

      emailCtrl.text = me?.email ?? '';
      phoneCtrl.clear();
      whatsappCtrl.clear();

      sscResCtrl.text = me?.sscResult ?? '';
      hscResCtrl.text = me?.hscResult ?? '';
      bscResCtrl.clear();
      ieltsCtrl.clear();

      sscYear = null;
      hscYear = null;

      form.sscTranscriptFile = null;
      form.hscTranscriptFile = null;
      form.bachelorTranscriptFile = null;
      form.ieltsPdfFile = null;
      form.sopFile = null;
      form.scholarshipFile = null;
      form.recommendationFiles = [];
      form.achievementFiles = [];

      errorText = null;
    });
  }

  Future<void> submit() async {
    if (submitting || picking) return;

    final name = nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => errorText = 'Name is required.');
      return;
    }

    final sscR = sscResCtrl.text.trim();
    final hscR = hscResCtrl.text.trim();

    if (sscR.isEmpty) {
      setState(() => errorText = 'SSC result is required.');
      return;
    }
    if (hscR.isEmpty) {
      setState(() => errorText = 'HSC result is required.');
      return;
    }
    if (sscYear == null) {
      setState(() => errorText = 'SSC passing year is required.');
      return;
    }
    if (hscYear == null) {
      setState(() => errorText = 'HSC passing year is required.');
      return;
    }
    if (form.sscTranscriptFile == null) {
      setState(() => errorText = 'SSC transcript file is required.');
      return;
    }
    if (form.hscTranscriptFile == null) {
      setState(() => errorText = 'HSC transcript file is required.');
      return;
    }

    if (degree == 'masters') {
      if (bscResCtrl.text.trim().isEmpty) {
        setState(() => errorText = 'BSc result is required for Masters.');
        return;
      }
      if (form.bachelorTranscriptFile == null) {
        setState(() => errorText = 'Bachelor transcript is required for Masters.');
        return;
      }
    }

    setState(() {
      submitting = true;
      errorText = null;
    });

    try {
      // Save form values
      form.name = name;
      form.shortDescription = shortCtrl.text.trim().isEmpty ? null : shortCtrl.text.trim();
      form.age = int.tryParse(ageCtrl.text.trim());

      form.email = emailCtrl.text.trim().isEmpty ? null : emailCtrl.text.trim();
      form.phone = phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim();
      form.whatsapp = whatsappCtrl.text.trim().isEmpty ? null : whatsappCtrl.text.trim();

      form.sscResult = sscR;
      form.hscResult = hscR;
      form.sscPassingYear = sscYear;
      form.hscPassingYear = hscYear;

      form.bachelorResult = bscResCtrl.text.trim().isEmpty ? null : bscResCtrl.text.trim();
      form.ieltsScore = ieltsCtrl.text.trim().isEmpty ? null : ieltsCtrl.text.trim();

      final uploader = _UploadApi();

      final sscTranscript = await uploader.uploadToS3(form.sscTranscriptFile!);
      final hscTranscript = await uploader.uploadToS3(form.hscTranscriptFile!);

      FileItem? bachelorTranscript;
      if (form.bachelorTranscriptFile != null) {
        bachelorTranscript = await uploader.uploadToS3(form.bachelorTranscriptFile!);
      }

      FileItem? ieltsPdf;
      if (form.ieltsPdfFile != null) {
        ieltsPdf = await uploader.uploadToS3(form.ieltsPdfFile!);
      }

      FileItem? sop;
      if (form.sopFile != null) {
        sop = await uploader.uploadToS3(form.sopFile!);
      }

      FileItem? scholarship;
      if (form.scholarshipFile != null) {
        scholarship = await uploader.uploadToS3(form.scholarshipFile!);
      }

      final recLetters = <FileItem>[];
      for (final f in form.recommendationFiles) {
        recLetters.add(await uploader.uploadToS3(f));
      }

      final achievements = <FileItem>[];
      for (final f in form.achievementFiles) {
        achievements.add(await uploader.uploadToS3(f));
      }

      final payload = <String, dynamic>{
        'university': widget.u.id,
        'name': form.name,
        'shortDescription': form.shortDescription,
        'age': form.age,
        'contactInfo': {
          'email': form.email,
          'phone': form.phone,
          'whatsapp': form.whatsapp,
        },
        'sscResult': form.sscResult,
        'sscPassingYear': form.sscPassingYear,
        'sscTranscript': sscTranscript.toJson(),
        'hscResult': form.hscResult,
        'hscPassingYear': form.hscPassingYear,
        'hscTranscript': hscTranscript.toJson(),
        'bachelorResult': form.bachelorResult,
        'bachelorTranscript': bachelorTranscript?.toJson(),
        'ieltsScore': form.ieltsScore,
        'ieltsPdf': ieltsPdf?.toJson(),
        'recommendationLetters': recLetters.map((e) => e.toJson()).toList(),
        'sop': sop?.toJson(),
        'scholarshipApplication': scholarship?.toJson(),
        'achievements': achievements.map((e) => e.toJson()).toList(),
      };

      await ApplicationApi().create(payload);

      if (!mounted) return;

      // Close sheet first
      Navigator.pop(context);

      // Show snackbar from parent context (not the sheet context)
      ScaffoldMessenger.of(widget.parentContext).showSnackBar(
        const SnackBar(content: Text('Application submitted successfully!')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => errorText = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (!mounted) return;
      setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFFF5F7FB);

    return FractionallySizedBox(
      heightFactor: 0.92,
      child: Container(
        decoration: const BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 10,
              bottom: 14 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Column(
              children: [
                // Handle
                Container(
                  height: 5,
                  width: 56,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 10),

                // Header
                Row(
                  children: [
                    IconButton(
                      onPressed: submitting ? null : () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    ),
                    Expanded(
                      child: Text(
                        'Apply to ${widget.u.universityName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                      ),
                    ),
                    TextButton(
                      onPressed: (submitting || picking) ? null : reset,
                      style: TextButton.styleFrom(foregroundColor: blue),
                      child: const Text('Reset', style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ],
                ),

                if (errorText != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE4E6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFFDA4AF)),
                    ),
                    child: Text(
                      errorText!,
                      style: const TextStyle(
                        color: Color(0xFF9F1239),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 10),

                // Scroll Area
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      children: [
                        _Card(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _CardTitle('Degree'),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  _ChoicePill(
                                    label: 'Undergraduate',
                                    selected: degree == 'undergraduate',
                                    onTap: (submitting || picking)
                                        ? null
                                        : () => setState(() => degree = 'undergraduate'),
                                  ),
                                  const SizedBox(width: 10),
                                  _ChoicePill(
                                    label: 'Masters',
                                    selected: degree == 'masters',
                                    onTap: (submitting || picking)
                                        ? null
                                        : () => setState(() => degree = 'masters'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        _Card(
                          child: Column(
                            children: [
                              _TextRow(
                                controller: nameCtrl,
                                label: 'Full name (required)',
                                hint: 'Your name',
                                icon: Icons.person,
                                enabled: !(submitting || picking),
                              ),
                              const _SoftDivider(),
                              _TextRow(
                                controller: ageCtrl,
                                label: 'Age (optional)',
                                hint: 'e.g. 22',
                                icon: Icons.numbers,
                                enabled: !(submitting || picking),
                                keyboardType: TextInputType.number,
                              ),
                              const _SoftDivider(),
                              _TextRow(
                                controller: shortCtrl,
                                label: 'Short description (optional)',
                                hint: 'Tell us about your goal',
                                icon: Icons.notes_rounded,
                                enabled: !(submitting || picking),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        _Card(
                          child: Column(
                            children: [
                              _TextRow(
                                controller: emailCtrl,
                                label: 'Email (optional)',
                                hint: 'example@email.com',
                                icon: Icons.email_outlined,
                                enabled: !(submitting || picking),
                                keyboardType: TextInputType.emailAddress,
                              ),
                              const _SoftDivider(),
                              _TextRow(
                                controller: phoneCtrl,
                                label: 'Phone (optional)',
                                hint: '01XXXXXXXXX',
                                icon: Icons.call_outlined,
                                enabled: !(submitting || picking),
                                keyboardType: TextInputType.phone,
                              ),
                              const _SoftDivider(),
                              _TextRow(
                                controller: whatsappCtrl,
                                label: 'WhatsApp (optional)',
                                hint: '01XXXXXXXXX',
                                icon: Icons.chat_bubble_outline,
                                enabled: !(submitting || picking),
                                keyboardType: TextInputType.phone,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        _Card(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _CardTitle('SSC (required)'),
                              const SizedBox(height: 10),
                              _TextRow(
                                controller: sscResCtrl,
                                label: 'SSC result (required)',
                                hint: 'e.g. GPA 5.00',
                                icon: Icons.check_circle_outline,
                                enabled: !(submitting || picking),
                              ),
                              const _SoftDivider(),
                              _YearDropdownRow(
                                label: 'SSC passing year (required)',
                                value: sscYear,
                                onChanged: (submitting || picking) ? null : (v) => setState(() => sscYear = v),
                                icon: Icons.calendar_month,
                              ),
                              const _SoftDivider(),
                              _FileRowPremium(
                                label: 'SSC transcript (required)',
                                fileName: form.sscTranscriptFile?.name,
                                onPick: (submitting || picking)
                                    ? null
                                    : () => pickSingleFile(
                                  label: 'SSC transcript',
                                  setFile: (f) => setState(() => form.sscTranscriptFile = f),
                                  allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
                                ),
                                onClear: (submitting || picking)
                                    ? null
                                    : () => setState(() => form.sscTranscriptFile = null),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        _Card(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _CardTitle('HSC (required)'),
                              const SizedBox(height: 10),
                              _TextRow(
                                controller: hscResCtrl,
                                label: 'HSC result (required)',
                                hint: 'e.g. GPA 5.00',
                                icon: Icons.check_circle,
                                enabled: !(submitting || picking),
                              ),
                              const _SoftDivider(),
                              _YearDropdownRow(
                                label: 'HSC passing year (required)',
                                value: hscYear,
                                onChanged: (submitting || picking) ? null : (v) => setState(() => hscYear = v),
                                icon: Icons.calendar_month,
                              ),
                              const _SoftDivider(),
                              _FileRowPremium(
                                label: 'HSC transcript (required)',
                                fileName: form.hscTranscriptFile?.name,
                                onPick: (submitting || picking)
                                    ? null
                                    : () => pickSingleFile(
                                  label: 'HSC transcript',
                                  setFile: (f) => setState(() => form.hscTranscriptFile = f),
                                  allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
                                ),
                                onClear: (submitting || picking)
                                    ? null
                                    : () => setState(() => form.hscTranscriptFile = null),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        _Card(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _CardTitle(
                                degree == 'masters'
                                    ? 'Bachelor (required for Masters)'
                                    : 'Bachelor (optional)',
                              ),
                              const SizedBox(height: 10),
                              _TextRow(
                                controller: bscResCtrl,
                                label: degree == 'masters' ? 'BSc result (required)' : 'BSc result (optional)',
                                hint: 'e.g. CGPA 3.50',
                                icon: Icons.workspace_premium_outlined,
                                enabled: !(submitting || picking),
                              ),
                              const _SoftDivider(),
                              _FileRowPremium(
                                label: degree == 'masters'
                                    ? 'Bachelor transcript (required)'
                                    : 'Bachelor transcript (optional)',
                                fileName: form.bachelorTranscriptFile?.name,
                                onPick: (submitting || picking)
                                    ? null
                                    : () => pickSingleFile(
                                  label: 'Bachelor transcript',
                                  setFile: (f) => setState(() => form.bachelorTranscriptFile = f),
                                  allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
                                ),
                                onClear: (submitting || picking)
                                    ? null
                                    : () => setState(() => form.bachelorTranscriptFile = null),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        _Card(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _CardTitle('English test (optional)'),
                              const SizedBox(height: 10),
                              _TextRow(
                                controller: ieltsCtrl,
                                label: 'IELTS score (optional)',
                                hint: 'e.g. 6.5',
                                icon: Icons.translate_rounded,
                                enabled: !(submitting || picking),
                              ),
                              const _SoftDivider(),
                              _FileRowPremium(
                                label: 'IELTS PDF (optional)',
                                fileName: form.ieltsPdfFile?.name,
                                onPick: (submitting || picking)
                                    ? null
                                    : () => pickSingleFile(
                                  label: 'IELTS PDF',
                                  setFile: (f) => setState(() => form.ieltsPdfFile = f),
                                  allowedExtensions: const ['pdf'],
                                ),
                                onClear: (submitting || picking)
                                    ? null
                                    : () => setState(() => form.ieltsPdfFile = null),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        _Card(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _CardTitle('Documents (optional)'),
                              const SizedBox(height: 10),
                              _FileRowPremium(
                                label: 'SOP (optional)',
                                fileName: form.sopFile?.name,
                                onPick: (submitting || picking)
                                    ? null
                                    : () => pickSingleFile(
                                  label: 'SOP',
                                  setFile: (f) => setState(() => form.sopFile = f),
                                  allowedExtensions: const ['pdf', 'doc', 'docx'],
                                ),
                                onClear: (submitting || picking)
                                    ? null
                                    : () => setState(() => form.sopFile = null),
                              ),
                              const _SoftDivider(),
                              _FileRowPremium(
                                label: 'Scholarship application (optional)',
                                fileName: form.scholarshipFile?.name,
                                onPick: (submitting || picking)
                                    ? null
                                    : () => pickSingleFile(
                                  label: 'Scholarship application',
                                  setFile: (f) => setState(() => form.scholarshipFile = f),
                                  allowedExtensions: const ['pdf', 'doc', 'docx'],
                                ),
                                onClear: (submitting || picking)
                                    ? null
                                    : () => setState(() => form.scholarshipFile = null),
                              ),
                              const _SoftDivider(),
                              _MultiFileRowPremium(
                                label: 'Recommendation letters (optional)',
                                count: form.recommendationFiles.length,
                                onPick: (submitting || picking)
                                    ? null
                                    : () => pickMultiFiles(
                                  label: 'Recommendation letters',
                                  setFiles: (list) => setState(() => form.recommendationFiles = list),
                                  allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'],
                                ),
                                onClear: (submitting || picking)
                                    ? null
                                    : () => setState(() => form.recommendationFiles = []),
                              ),
                              const _SoftDivider(),
                              _MultiFileRowPremium(
                                label: 'Achievements (optional)',
                                count: form.achievementFiles.length,
                                onPick: (submitting || picking)
                                    ? null
                                    : () => pickMultiFiles(
                                  label: 'Achievements',
                                  setFiles: (list) => setState(() => form.achievementFiles = list),
                                  allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
                                ),
                                onClear: (submitting || picking)
                                    ? null
                                    : () => setState(() => form.achievementFiles = []),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Sticky Submit
                Container(
                  padding: const EdgeInsets.only(top: 10),
                  decoration: BoxDecoration(
                    color: bg,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(.06),
                        blurRadius: 18,
                        offset: const Offset(0, -8),
                      )
                    ],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: (submitting || picking) ? null : submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      icon: submitting
                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                          : const Icon(Icons.send_rounded, size: 18),
                      label: Text(
                        submitting ? 'Submitting...' : 'Submit application',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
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

/* ---------------- Upload API ---------------- */

class _UploadApi {
  final _base = ApiConfig.baseUrl;

  Future<Map<String, dynamic>> presign({
    required String fileName,
    required String fileType,
  }) async {
    final token = await SecureStore.getToken();
    if (token == null) throw Exception('You are not logged in.');

    final res = await http.post(
      Uri.parse('$_base/api/upload/presign'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'fileName': fileName, 'fileType': fileType}),
    );

    final data = jsonDecode(res.body);
    if (res.statusCode != 200) {
      throw Exception(data['message'] ?? 'Presign failed');
    }
    return data;
  }

  Future<FileItem> uploadToS3(_PickedFile f) async {
    final signed = await presign(fileName: f.name, fileType: f.mimeType);

    final uploadUrl = signed['uploadUrl'] as String?;
    final key = signed['key'] as String?;
    final url = signed['url'] as String?;

    if (uploadUrl == null || key == null || url == null) {
      throw Exception('Invalid presign response');
    }

    final putRes = await http.put(
      Uri.parse(uploadUrl),
      headers: {'Content-Type': f.mimeType},
      body: f.bytes,
    );

    if (putRes.statusCode < 200 || putRes.statusCode >= 300) {
      throw Exception('S3 upload failed (${putRes.statusCode})');
    }

    return FileItem(url: url, key: key);
  }
}

/* ---------------- Models ---------------- */

class _ApplyFormData {
  String name;
  String? shortDescription;
  int? age;

  String? email;
  String? phone;
  String? whatsapp;

  String? sscResult;
  int? sscPassingYear;
  _PickedFile? sscTranscriptFile;

  String? hscResult;
  int? hscPassingYear;
  _PickedFile? hscTranscriptFile;

  String? bachelorResult;
  _PickedFile? bachelorTranscriptFile;

  String? ieltsScore;
  _PickedFile? ieltsPdfFile;

  List<_PickedFile> recommendationFiles;
  _PickedFile? sopFile;

  _PickedFile? scholarshipFile;
  List<_PickedFile> achievementFiles;

  _ApplyFormData({
    required this.name,
    this.shortDescription,
    this.age,
    this.email,
    this.phone,
    this.whatsapp,
    this.sscResult,
    this.sscPassingYear,
    this.sscTranscriptFile,
    this.hscResult,
    this.hscPassingYear,
    this.hscTranscriptFile,
    this.bachelorResult,
    this.bachelorTranscriptFile,
    this.ieltsScore,
    this.ieltsPdfFile,
    this.recommendationFiles = const [],
    this.sopFile,
    this.scholarshipFile,
    this.achievementFiles = const [],
  });
}

class _PickedFile {
  final String name;
  final Uint8List bytes;
  final String mimeType;

  _PickedFile({
    required this.name,
    required this.bytes,
    required this.mimeType,
  });
}

String _guessMimeFromName(String name) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.pdf')) return 'application/pdf';
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
  if (lower.endsWith('.doc')) return 'application/msword';
  if (lower.endsWith('.docx')) {
    return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
  }
  return 'application/octet-stream';
}

/* ---------------- UI helpers (Premium) ---------------- */

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            blurRadius: 16,
            offset: Offset(0, 10),
            color: Color(0x16000000),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CardTitle extends StatelessWidget {
  final String text;
  const _CardTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
    );
  }
}

class _SoftDivider extends StatelessWidget {
  const _SoftDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(height: 14, thickness: 1, color: Colors.grey.shade100);
  }
}

class _IconBox extends StatelessWidget {
  final IconData icon;
  const _IconBox({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      width: 38,
      decoration: BoxDecoration(
        color: const Color(0xFFE0EDFF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, size: 19, color: const Color(0xFF2563EB)),
    );
  }
}

class _TextRow extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool enabled;
  final TextInputType? keyboardType;

  const _TextRow({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.enabled,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _IconBox(icon: icon),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: controller,
            enabled: enabled,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              labelText: label,
              hintText: hint,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
      ],
    );
  }
}

class _YearDropdownRow extends StatelessWidget {
  final String label;
  final int? value;
  final ValueChanged<int?>? onChanged;
  final IconData icon;

  const _YearDropdownRow({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().year;
    final years = List.generate(30, (i) => now - i);

    return Row(
      children: [
        _IconBox(icon: icon),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<int?>(
            value: value,
            items: [
              const DropdownMenuItem<int?>(value: null, child: Text('Select year')),
              ...years.map((y) => DropdownMenuItem<int?>(value: y, child: Text('$y'))),
            ],
            onChanged: onChanged,
            decoration: InputDecoration(
              labelText: label,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
      ],
    );
  }
}

class _ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2563EB);

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFE0EDFF) : const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 12,
                color: selected ? blue : Colors.grey.shade700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FileRowPremium extends StatelessWidget {
  final String label;
  final String? fileName;
  final VoidCallback? onPick;
  final VoidCallback? onClear;

  const _FileRowPremium({
    required this.label,
    required this.fileName,
    required this.onPick,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2563EB);
    final hasFile = (fileName ?? '').trim().isNotEmpty;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _IconBox(icon: Icons.attach_file_rounded),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: hasFile
                        ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0EDFF),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFD6E6FF)),
                      ),
                      child: Text(
                        fileName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: blue,
                          fontWeight: FontWeight.w900,
                          fontSize: 12.5,
                        ),
                      ),
                    )
                        : Text(
                      'No file selected',
                      style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: onPick,
                    style: FilledButton.styleFrom(
                      backgroundColor: blue,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('Choose', style: TextStyle(fontWeight: FontWeight.w900)),
                  ),
                  if (hasFile) ...[
                    const SizedBox(width: 6),
                    IconButton(
                      onPressed: onClear,
                      icon: const Icon(Icons.close_rounded),
                      color: Colors.grey.shade700,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MultiFileRowPremium extends StatelessWidget {
  final String label;
  final int count;
  final VoidCallback? onPick;
  final VoidCallback? onClear;

  const _MultiFileRowPremium({
    required this.label,
    required this.count,
    required this.onPick,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2563EB);
    final hasFiles = count > 0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _IconBox(icon: Icons.folder_open_rounded),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: hasFiles
                        ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0EDFF),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFD6E6FF)),
                      ),
                      child: Text(
                        '$count files selected',
                        style: const TextStyle(
                          color: blue,
                          fontWeight: FontWeight.w900,
                          fontSize: 12.5,
                        ),
                      ),
                    )
                        : Text(
                      'No files selected',
                      style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: onPick,
                    style: FilledButton.styleFrom(
                      backgroundColor: blue,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('Choose', style: TextStyle(fontWeight: FontWeight.w900)),
                  ),
                  if (hasFiles) ...[
                    const SizedBox(width: 6),
                    IconButton(
                      onPressed: onClear,
                      icon: const Icon(Icons.close_rounded),
                      color: Colors.grey.shade700,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

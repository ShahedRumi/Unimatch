import 'package:flutter/material.dart';

import '../../api/university_api.dart';
import '../../models/university.dart';
import '../../models/user.dart';
import '../../storage/secure_store.dart';

import '../explore/university_detail.dart';

/* ---------------- CONSTANTS ---------------- */

const List<String> kCountries = [
  "USA",
  "Canada",
  "Bangladesh",
  "Australia",
  "Austria",
  "Japan",
  "South Korea",
  "Germany",
  "Italy",
  "UK",
];

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _api = UniversityApi();

  bool _loading = true;
  String? _error;

  List<University> _items = [];

  final _searchController = TextEditingController();

  // filters
  String _degree = 'undergraduate'; // API expects: undergraduate / masters
  String? _location;
  String? _ssc;
  String? _hsc;
  String? _english;
  String? _bsc;

  // user
  User? _me;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final me = await SecureStore.getUser();
    if (!mounted) return;

    setState(() {
      _me = me;
      _location = (me?.country ?? '').trim().isEmpty ? null : me!.country!.trim();
      _ssc = (me?.sscResult ?? '').trim().isEmpty ? null : me!.sscResult!.trim();
      _hsc = (me?.hscResult ?? '').trim().isEmpty ? null : me!.hscResult!.trim();
    });

    final hasAnyPrefill =
        (_location ?? '').isNotEmpty || (_ssc ?? '').isNotEmpty || (_hsc ?? '').isNotEmpty;

    if (hasAnyPrefill) {
      await _applyFilter();
    } else {
      await _loadAll();
    }
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await _api.getAll();
      if (!mounted) return;
      setState(() => _items = data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _searchByName() async {
    final q = _searchController.text.trim();
    if (q.isEmpty) {
      // if search cleared, show current filtered list
      await _applyFilter();
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await _api.searchByName(q);
      if (!mounted) return;
      setState(() => _items = data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _applyFilter() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await _api.filter(
        degree: _degree,
        location: _location,
        ssc: _ssc,
        hsc: _hsc,
        english: _english,
        bsc: _bsc,
      );
      if (!mounted) return;
      setState(() => _items = data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openFilterSheet() {
    final locationCtrl = TextEditingController(text: _location ?? '');
    final sscCtrl = TextEditingController(text: _ssc ?? '');
    final hscCtrl = TextEditingController(text: _hsc ?? '');
    final engCtrl = TextEditingController(text: _english ?? '');
    final bscCtrl = TextEditingController(text: _bsc ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        String tempDegree = _degree;

        return StatefulBuilder(
          builder: (context, setSheet) {
            return Container(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 12,
                bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFFF5F7FB),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 5,
                    width: 56,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Filter universities',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setSheet(() {
                            tempDegree = 'undergraduate';
                            locationCtrl.clear();
                            sscCtrl.clear();
                            hscCtrl.clear();
                            engCtrl.clear();
                            bscCtrl.clear();
                          });
                        },
                        child: const Text('Reset'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  _PremiumCard(
                    child: Column(
                      children: [
                        _DropdownRow(
                          label: 'Degree',
                          value: tempDegree,
                          items: const [
                            DropdownMenuItem(value: 'undergraduate', child: Text('Undergraduate (Bachelor)')),
                            DropdownMenuItem(value: 'masters', child: Text('Masters')),
                          ],
                          onChanged: (v) => setSheet(() => tempDegree = v ?? tempDegree),
                          icon: Icons.school_rounded,
                        ),
                        const _SoftDivider(),

                        _DropdownRow(
                          label: 'Location',
                          value: locationCtrl.text.isEmpty ? null : locationCtrl.text,
                          items: [
                            const DropdownMenuItem<String?>(value: null, child: Text('All countries')),
                            ...kCountries.map((c) => DropdownMenuItem<String?>(value: c, child: Text(c))),
                          ],
                          onChanged: (v) => setSheet(() => locationCtrl.text = (v ?? '')),
                          icon: Icons.public,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  _PremiumCard(
                    child: Column(
                      children: [
                        _TextRow(
                          controller: sscCtrl,
                          label: 'SSC requirement (text match)',
                          hint: 'e.g. 5.00 / GPA / A',
                          icon: Icons.check_circle_outline_rounded,
                        ),
                        const _SoftDivider(),
                        _TextRow(
                          controller: hscCtrl,
                          label: 'HSC requirement (text match)',
                          hint: 'e.g. 5.00 / GPA / A',
                          icon: Icons.check_circle_rounded,
                        ),
                        const _SoftDivider(),
                        _TextRow(
                          controller: engCtrl,
                          label: 'English score (text match)',
                          hint: 'e.g. IELTS 6.5 / Duolingo',
                          icon: Icons.translate_rounded,
                        ),
                        const _SoftDivider(),
                        _TextRow(
                          controller: bscCtrl,
                          label: 'BSc result (Masters only)',
                          hint: 'e.g. CGPA 3.0',
                          icon: Icons.workspace_premium_rounded,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: const Text('Close'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () async {
                            Navigator.pop(context);

                            setState(() {
                              _degree = tempDegree;
                              _location = locationCtrl.text.trim().isEmpty ? null : locationCtrl.text.trim();
                              _ssc = sscCtrl.text.trim().isEmpty ? null : sscCtrl.text.trim();
                              _hsc = hscCtrl.text.trim().isEmpty ? null : hscCtrl.text.trim();
                              _english = engCtrl.text.trim().isEmpty ? null : engCtrl.text.trim();
                              _bsc = bscCtrl.text.trim().isEmpty ? null : bscCtrl.text.trim();
                            });

                            await _applyFilter();
                          },
                          icon: const Icon(Icons.tune_rounded),
                          label: const Text('Apply', style: TextStyle(fontWeight: FontWeight.w700)),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openDetails(University u) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UniversityDetailScreen(university: u),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Explore universities',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(
                _me == null
                    ? 'Search by name or use filters to narrow down.'
                    : 'Welcome, ${_me!.firstName}. Filters prefilled from your profile.',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _searchByName(),
                      decoration: InputDecoration(
                        hintText: 'Search university name...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          blurRadius: 14,
                          offset: Offset(0, 8),
                          color: Color(0x14000000),
                        ),
                      ],
                    ),
                    child: IconButton(
                      tooltip: 'Filter',
                      onPressed: _openFilterSheet,
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Chip(
                    text: _degree == 'masters' ? 'Masters' : 'Undergraduate',
                    icon: Icons.school_rounded,
                    onRemove: () async {
                      setState(() => _degree = 'undergraduate');
                      await _applyFilter();
                    },
                  ),
                  if ((_location ?? '').isNotEmpty)
                    _Chip(
                      text: _location!,
                      icon: Icons.public,
                      onRemove: () async {
                        setState(() => _location = null);
                        await _applyFilter();
                      },
                    ),
                  if ((_ssc ?? '').isNotEmpty)
                    _Chip(
                      text: 'SSC: $_ssc',
                      icon: Icons.check_circle_outline_rounded,
                      onRemove: () async {
                        setState(() => _ssc = null);
                        await _applyFilter();
                      },
                    ),
                  if ((_hsc ?? '').isNotEmpty)
                    _Chip(
                      text: 'HSC: $_hsc',
                      icon: Icons.check_circle_rounded,
                      onRemove: () async {
                        setState(() => _hsc = null);
                        await _applyFilter();
                      },
                    ),
                  if ((_english ?? '').isNotEmpty)
                    _Chip(
                      text: 'English: $_english',
                      icon: Icons.translate_rounded,
                      onRemove: () async {
                        setState(() => _english = null);
                        await _applyFilter();
                      },
                    ),
                  if ((_bsc ?? '').isNotEmpty)
                    _Chip(
                      text: 'BSc: $_bsc',
                      icon: Icons.workspace_premium_rounded,
                      onRemove: () async {
                        setState(() => _bsc = null);
                        await _applyFilter();
                      },
                    ),
                ],
              ),

              const SizedBox(height: 14),

              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? _ErrorState(message: _error!, onRetry: _init)
                    : _items.isEmpty
                    ? const _EmptyState()
                    : ListView.separated(
                  padding: const EdgeInsets.only(bottom: 18),
                  itemCount: _items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    return _UniversityCard(
                      u: _items[i],
                      onTap: () => _openDetails(_items[i]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ---------------- UI WIDGETS ---------------- */

class _UniversityCard extends StatelessWidget {
  final University u;
  final VoidCallback onTap;

  const _UniversityCard({required this.u, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final image = (u.imageUrl ?? '').trim();
    final hasImage = image.isNotEmpty && (image.startsWith('http://') || image.startsWith('https://'));

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              blurRadius: 16,
              offset: Offset(0, 10),
              color: Color(0x16000000),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(20)),
              child: Hero(
                tag: 'university-image-${u.id}',
                child: Container(
                  height: 96,
                  width: 96,
                  color: const Color(0xFFE0EDFF),
                  child: hasImage
                      ? Image.network(
                    image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.school_rounded,
                      color: Color(0xFF2563EB),
                      size: 30,
                    ),
                  )
                      : const Icon(
                    Icons.school_rounded,
                    color: Color(0xFF2563EB),
                    size: 30,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      u.universityName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 6),
                    if ((u.location ?? '').trim().isNotEmpty)
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined, size: 14, color: Colors.grey.shade600),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              u.location!.trim(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    if ((u.shortDetails ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        u.shortDetails!.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700, height: 1.35),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.chevron_right_rounded, color: Colors.grey),
            )
          ],
        ),
      ),
    );
  }
}

class _PremiumCard extends StatelessWidget {
  final Widget child;
  const _PremiumCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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

class _SoftDivider extends StatelessWidget {
  const _SoftDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, thickness: 1, color: Colors.grey.shade100);
  }
}

class _DropdownRow extends StatelessWidget {
  final String label;
  final String? value;
  final List<DropdownMenuItem<String?>> items;
  final ValueChanged<String?> onChanged;
  final IconData icon;

  const _DropdownRow({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFE0EDFF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 19, color: const Color(0xFF2563EB)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<String?>(
              value: value,
              items: items,
              onChanged: onChanged,
              decoration: InputDecoration(
                labelText: label,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TextRow extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;

  const _TextRow({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFE0EDFF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 19, color: const Color(0xFF2563EB)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: label,
                hintText: hint,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final IconData icon;
  final VoidCallback onRemove;

  const _Chip({required this.text, required this.icon, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(
            blurRadius: 14,
            offset: Offset(0, 8),
            color: Color(0x12000000),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF2563EB)),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: onRemove,
            borderRadius: BorderRadius.circular(999),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Icon(Icons.close_rounded, size: 14, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        "No universities found.\nTry searching another name or adjusting filters.",
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.35),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 34, color: Colors.redAccent),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700, height: 1.35),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text("Retry"),
            ),
          ],
        ),
      ),
    );
  }
}

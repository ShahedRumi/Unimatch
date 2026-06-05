import 'package:flutter/material.dart';
import '../../models/university.dart';
import 'university_apply_sheet.dart';

class UniversityDetailScreen extends StatefulWidget {
  final University university;

  const UniversityDetailScreen({
    super.key,
    required this.university,
  });

  @override
  State<UniversityDetailScreen> createState() =>
      _UniversityDetailScreenState();
}

class _UniversityDetailScreenState extends State<UniversityDetailScreen> {
  int _tab = 0; // 0=Undergrad, 1=Masters, 2=Support

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2563EB);
    const bg = Color(0xFFF5F7FB);

    final u = widget.university;
    final image = (u.imageUrl ?? '').trim();
    final hasImage =
        image.isNotEmpty && (image.startsWith('http'));

    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        slivers: [
          /// HEADER
          SliverAppBar(
            backgroundColor: Colors.black,
            expandedHeight: 260,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'university-image-${u.id}',
                    child: hasImage
                        ? Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _HeaderFallback(),
                    )
                        : _HeaderFallback(),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(.65),
                          Colors.transparent,
                          Colors.black.withOpacity(.75),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: _HeaderTitle(
                      name: u.universityName,
                      location: (u.location ?? '').trim(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// CONTENT
          SliverToBoxAdapter(
            child: Padding(
              padding:
              const EdgeInsets.fromLTRB(16, 14, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if ((u.shortDetails ?? '').trim().isNotEmpty)
                    _InfoCard(
                      child: Text(
                        u.shortDetails!.trim(),
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                          height: 1.45,
                        ),
                      ),
                    ),

                  const SizedBox(height: 14),

                  /// TABS
                  _TabsBar(
                    tab: _tab,
                    onChanged: (t) => setState(() => _tab = t),
                  ),

                  const SizedBox(height: 14),

                  if (_tab == 0)
                    _SectionCard(
                      title: 'Undergraduate requirements',
                      icon: Icons.school_rounded,
                      children: [
                        _KV('SSC result', u.undergraduate?.sscResult),
                        _KV('HSC result', u.undergraduate?.hscResult),
                        _KV('English score',
                            u.undergraduate?.englishScore),
                        _KV('Application fee',
                            u.undergraduate?.applicationFee),
                        _KV('Deadlines',
                            u.undergraduate?.applicationDeadlines),
                        _KV('Tuition fee',
                            u.undergraduate?.tuitionFee),
                      ],
                    )
                  else if (_tab == 1)
                    _SectionCard(
                      title: 'Masters requirements',
                      icon: Icons.workspace_premium_rounded,
                      children: [
                        _KV('SSC result', u.masters?.sscResult),
                        _KV('HSC result', u.masters?.hscResult),
                        _KV('BSc result', u.masters?.bscResult),
                        _KV('English score',
                            u.masters?.englishScore),
                        _KV('Application fee',
                            u.masters?.applicationFee),
                        _KV('Deadlines',
                            u.masters?.applicationDeadlines),
                        _KV('Tuition fee',
                            u.masters?.tuitionFee),
                      ],
                    )
                  else
                    _SectionCard(
                      title: 'Support & contact',
                      icon: Icons.support_agent_rounded,
                      children: [
                        _KV('Email',
                            u.supportAndContact?.email),
                        _KV('Phone',
                            u.supportAndContact?.phone),
                        _KV('WhatsApp',
                            u.supportAndContact?.whatsapp),
                        _KV('Website',
                            u.supportAndContact?.website),
                        _KV('Office address',
                            u.supportAndContact?.officeAddress),
                        _KV('Note',
                            u.supportAndContact?.note),
                      ],
                    ),

                  const SizedBox(height: 90),
                ],
              ),
            ),
          ),
        ],
      ),

      /// APPLY BUTTON
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding:
          const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: FilledButton.icon(
            onPressed: () =>
                UniversityApplySheet.open(context, u),
            style: FilledButton.styleFrom(
              backgroundColor: blue,
              padding:
              const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
            ),
            icon: const Icon(Icons.send_rounded, size: 18),
            label: const Text(
              'Apply now',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/* ---------------- PREMIUM HELPERS ---------------- */

class _HeaderFallback extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black12,
      child: const Center(
        child:
        Icon(Icons.school_rounded, color: Colors.white, size: 44),
      ),
    );
  }
}

class _HeaderTitle extends StatelessWidget {
  final String name;
  final String location;

  const _HeaderTitle({required this.name, required this.location});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        if (location.isNotEmpty)
          Row(
            children: [
              const Icon(Icons.location_on_rounded,
                  size: 16, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                location,
                style: const TextStyle(
                    color: Colors.white, fontSize: 12),
              ),
            ],
          ),
      ],
    );
  }
}

class _TabsBar extends StatelessWidget {
  final int tab;
  final ValueChanged<int> onChanged;

  const _TabsBar({required this.tab, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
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
          _TabPill('Undergraduate', tab == 0, () => onChanged(0)),
          _TabPill('Masters', tab == 1, () => onChanged(1)),
          _TabPill('Support', tab == 2, () => onChanged(2)),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabPill(this.label, this.selected, this.onTap);

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2563EB);

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color:
            selected ? const Color(0xFFE0EDFF) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color:
                selected ? blue : Colors.grey.shade700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Widget child;
  const _InfoCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
              blurRadius: 16,
              offset: Offset(0, 10),
              color: Color(0x16000000)),
        ],
      ),
      child: child,
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2563EB);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
              blurRadius: 16,
              offset: Offset(0, 10),
              color: Color(0x16000000)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0EDFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: blue, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

/// ✅ FIXED REQUIREMENTS ROW (NO BAD PILLS)
class _KV extends StatelessWidget {
  final String k;
  final String? v;

  const _KV(this.k, this.v);

  bool _isShort(String s) => s.length <= 14;

  bool _isNumeric(String s) =>
      RegExp(r'^[0-9.,]+$').hasMatch(s);

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2563EB);
    final value = (v ?? '').trim();
    final empty = value.isEmpty;

    final useChip =
        !empty && _isShort(value) && _isNumeric(value);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              k,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Flexible(
            child: Align(
              alignment: Alignment.topRight,
              child: empty
                  ? Text(
                '-',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              )
                  : (useChip
                  ? Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0EDFF),
                  borderRadius:
                  BorderRadius.circular(999),
                ),
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: blue,
                  ),
                ),
              )
                  : Text(
                value,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0B1B3A),
                ),
              )),
            ),
          ),
        ],
      ),
    );
  }
}

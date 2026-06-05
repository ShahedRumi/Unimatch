import 'package:flutter/material.dart';

import '../../models/user.dart';
import '../../storage/secure_store.dart';
import '../../utils/countrypicker.dart';

class AcademicDetailsScreen extends StatefulWidget {
  const AcademicDetailsScreen({super.key});

  @override
  State<AcademicDetailsScreen> createState() => _AcademicDetailsScreenState();
}

class _AcademicDetailsScreenState extends State<AcademicDetailsScreen> {
  final _formKey = GlobalKey<FormState>();

  User? _user;
  bool _loading = true;
  bool _isEditing = false;

  // Controllers (mapped from User)
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _country = TextEditingController();
  final _region = TextEditingController();
  final _address = TextEditingController();
  final _ssc = TextEditingController();
  final _hsc = TextEditingController();
  final _goal = TextEditingController();

  // To restore on cancel
  Map<String, String> _snapshot = {};

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final u = await SecureStore.getUser();
    if (!mounted) return;

    _user = u;

    // Fill controllers from user
    _firstName.text = u?.firstName ?? "";
    _lastName.text = u?.lastName ?? "";
    _email.text = u?.email ?? "";
    _country.text = u?.country ?? "";
    _region.text = u?.region ?? "";
    _address.text = u?.address ?? "";
    _ssc.text = u?.sscResult ?? "";
    _hsc.text = u?.hscResult ?? "";
    _goal.text = u?.goal ?? "";

    // snapshot for cancel
    _snapshot = _currentFormMap();

    setState(() => _loading = false);
  }

  Map<String, String> _currentFormMap() => {
    "firstName": _firstName.text,
    "lastName": _lastName.text,
    "email": _email.text,
    "country": _country.text,
    "region": _region.text,
    "address": _address.text,
    "ssc": _ssc.text,
    "hsc": _hsc.text,
    "goal": _goal.text,
  };

  void _restoreSnapshot() {
    _firstName.text = _snapshot["firstName"] ?? "";
    _lastName.text = _snapshot["lastName"] ?? "";
    _email.text = _snapshot["email"] ?? "";
    _country.text = _snapshot["country"] ?? "";
    _region.text = _snapshot["region"] ?? "";
    _address.text = _snapshot["address"] ?? "";
    _ssc.text = _snapshot["ssc"] ?? "";
    _hsc.text = _snapshot["hsc"] ?? "";
    _goal.text = _snapshot["goal"] ?? "";
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _country.dispose();
    _region.dispose();
    _address.dispose();
    _ssc.dispose();
    _hsc.dispose();
    _goal.dispose();
    super.dispose();
  }

  void _toggleEdit() {
    if (_isEditing) return;
    setState(() => _isEditing = true);
  }

  void _cancelEdit() {
    _restoreSnapshot();
    setState(() => _isEditing = false);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    // ✅ This page currently edits locally only (UI/UX).
    // Later we can connect to PUT /api/users/me/profile and then save SecureStore user.
    _snapshot = _currentFormMap();

    setState(() => _isEditing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Saved locally (API update can be added)."),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fullName =
    ("${_firstName.text.trim()} ${_lastName.text.trim()}").trim();
    final initial = (fullName.isNotEmpty ? fullName[0] : "U").toUpperCase();

    final pic = (_user?.profilePicture ?? "").trim();
    final hasPic = pic.isNotEmpty &&
        (pic.startsWith("http://") || pic.startsWith("https://"));

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: const Color(0xFFF5F7FB),
            elevation: 0,
            title: const Text("Academic details"),
            actions: [
              IconButton(
                tooltip: "Refresh",
                onPressed: _loadUser,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),

          // Premium Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
              child: _PremiumHeader(
                title: fullName.isEmpty ? "Student" : fullName,
                subtitle: _email.text.trim().isEmpty
                    ? "student@example.com"
                    : _email.text.trim(),
                initial: initial,
                hasPic: hasPic,
                picUrl: pic,
                isEditing: _isEditing,
                onEdit: _toggleEdit,
                onSave: _save,
                onCancel: _cancelEdit,
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _SectionTitle(
                title: "Personal",
                subtitle:
                "Basic details used to personalize recommendations",
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
              child: _Card(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _Field(
                        controller: _firstName,
                        label: "First name",
                        icon: Icons.badge_outlined,
                        readOnly: !_isEditing,
                        validator: (v) =>
                        (v ?? "").trim().isEmpty ? "Required" : null,
                      ),
                      const _SoftDivider(),
                      _Field(
                        controller: _lastName,
                        label: "Last name",
                        icon: Icons.badge_outlined,
                        readOnly: !_isEditing,
                        validator: (v) =>
                        (v ?? "").trim().isEmpty ? "Required" : null,
                      ),
                      const _SoftDivider(),
                      _Field(
                        controller: _email,
                        label: "Email",
                        icon: Icons.email_outlined,
                        readOnly: true, // keep email non-editable
                      ),
                      const _SoftDivider(),

                      // Country picker
                      _Field(
                        controller: _country,
                        label: "Country",
                        icon: Icons.public,
                        readOnly: !_isEditing,
                        onTap: !_isEditing
                            ? null
                            : () {
                          showCountryPickerDialog(
                            context: context,
                            onSelect: (c) => _country.text = c,
                          );
                        },
                        suffixIcon: _isEditing
                            ? Icons.keyboard_arrow_down_rounded
                            : null,
                        validator: (v) => (v ?? "").trim().isEmpty
                            ? "Select your country"
                            : null,
                      ),
                      const _SoftDivider(),
                      _Field(
                        controller: _region,
                        label: "Region / State",
                        icon: Icons.map_outlined,
                        readOnly: !_isEditing,
                      ),
                      const _SoftDivider(),
                      _Field(
                        controller: _address,
                        label: "Address",
                        icon: Icons.location_on_outlined,
                        readOnly: !_isEditing,
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _SectionTitle(
                title: "Academics",
                subtitle:
                "Your grades help us filter universities accurately",
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
              child: _Card(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _Field(
                            controller: _ssc,
                            label: "SSC (GPA)",
                            icon: Icons.school_outlined,
                            readOnly: !_isEditing,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            validator: (v) {
                              final t = (v ?? "").trim();
                              if (t.isEmpty) return null;
                              final gpa = double.tryParse(t);
                              if (gpa == null) return "Invalid";
                              if (gpa < 0 || gpa > 5) return "0 - 5";
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _Field(
                            controller: _hsc,
                            label: "HSC (GPA)",
                            icon: Icons.school_rounded,
                            readOnly: !_isEditing,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            validator: (v) {
                              final t = (v ?? "").trim();
                              if (t.isEmpty) return null;
                              final gpa = double.tryParse(t);
                              if (gpa == null) return "Invalid";
                              if (gpa < 0 || gpa > 5) return "0 - 5";
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const _SoftDivider(),
                    _Field(
                      controller: _goal,
                      label: "Goal / Career plan",
                      icon: Icons.flag_outlined,
                      readOnly: !_isEditing,
                      maxLines: 4,
                      hint:
                      "Example: Study CS and become a software engineer",
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 26)),
        ],
      ),
    );
  }
}

class _PremiumHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String initial;
  final bool hasPic;
  final String picUrl;

  final bool isEditing;
  final VoidCallback onEdit;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  const _PremiumHeader({
    required this.title,
    required this.subtitle,
    required this.initial,
    required this.hasPic,
    required this.picUrl,
    required this.isEditing,
    required this.onEdit,
    required this.onSave,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2563EB), Color(0xFF60A5FA)],
        ),
        boxShadow: const [
          BoxShadow(
            blurRadius: 18,
            offset: Offset(0, 10),
            color: Color(0x22000000),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.35),
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 34,
              backgroundColor: Colors.white.withOpacity(0.25),
              backgroundImage: hasPic ? NetworkImage(picUrl) : null,
              child: hasPic
                  ? null
                  : Transform.translate(
                offset: const Offset(0, 1.5),
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),

                // Actions
                Row(
                  children: [
                    if (!isEditing)
                      _HeaderButton(
                        text: "Edit",
                        icon: Icons.edit_outlined,
                        onTap: onEdit,
                      )
                    else ...[
                      _HeaderButton(
                        text: "Save",
                        icon: Icons.check_rounded,
                        onTap: onSave,
                        filled: true,
                      ),
                      const SizedBox(width: 10),
                      _HeaderButton(
                        text: "Cancel",
                        icon: Icons.close_rounded,
                        onTap: onCancel,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  const _HeaderButton({
    required this.text,
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: filled ? Colors.white : Colors.white.withOpacity(0.18),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withOpacity(0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: filled ? const Color(0xFF2563EB) : Colors.white,
            ),
            const SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: filled ? const Color(0xFF2563EB) : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            height: 1.35,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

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

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool readOnly;
  final int maxLines;
  final String? hint;
  final TextInputType? keyboardType;
  final VoidCallback? onTap;
  final IconData? suffixIcon;
  final String? Function(String?)? validator;

  const _Field({
    required this.controller,
    required this.label,
    required this.icon,
    required this.readOnly,
    this.maxLines = 1,
    this.hint,
    this.keyboardType,
    this.onTap,
    this.suffixIcon,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final filled = readOnly;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon),
          suffixIcon: suffixIcon == null ? null : Icon(suffixIcon),
          filled: filled,
          fillColor: filled ? const Color(0xFFF3F4F6) : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.3),
          ),
        ),
      ),
    );
  }
}

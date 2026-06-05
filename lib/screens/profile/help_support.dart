import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _supportEmail = 'support@unimatch.app';
  static const _whatsApp = '+8801XXXXXXXXX'; // change
  static const _phone = '+8801XXXXXXXXX'; // change
  static const _faqUrl = 'https://example.com/faq'; // change
  static const _privacyUrl = 'https://example.com/privacy'; // change
  static const _termsUrl = 'https://example.com/terms'; // change

  void _copy(BuildContext context, String text, String label) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$label copied')),
      );
    }
  }

  void _showInfoDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text('Help & Support'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          children: [
            // Top card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 10,
                    offset: Offset(0, 6),
                    color: Color(0x14000000),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    height: 44,
                    width: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0EDFF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.support_agent_rounded,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Need help?',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Contact us anytime. We usually reply within 24 hours.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Contact section
            _SectionTitle(title: 'Contact'),
            _Card(
              child: Column(
                children: [
                  _SupportTile(
                    icon: Icons.email_rounded,
                    title: 'Email us',
                    subtitle: _supportEmail,
                    onTap: () => _copy(context, _supportEmail, 'Email'),
                    trailing: const Icon(Icons.copy_rounded, size: 18, color: Colors.grey),
                  ),
                  const _Line(),
                  _SupportTile(
                    icon: Icons.chat_rounded,
                    title: 'WhatsApp',
                    subtitle: _whatsApp,
                    onTap: () => _copy(context, _whatsApp, 'WhatsApp number'),
                    trailing: const Icon(Icons.copy_rounded, size: 18, color: Colors.grey),
                  ),
                  const _Line(),
                  _SupportTile(
                    icon: Icons.call_rounded,
                    title: 'Call',
                    subtitle: _phone,
                    onTap: () => _copy(context, _phone, 'Phone number'),
                    trailing: const Icon(Icons.copy_rounded, size: 18, color: Colors.grey),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // FAQs / Links (for now we just show dialog with links text)
            _SectionTitle(title: 'Resources'),
            _Card(
              child: Column(
                children: [
                  _SupportTile(
                    icon: Icons.help_outline_rounded,
                    title: 'FAQs',
                    subtitle: 'Common questions & answers',
                    onTap: () => _showInfoDialog(
                      context,
                      'FAQs',
                      'Open this link in your browser:\n\n$_faqUrl',
                    ),
                  ),
                  const _Line(),
                  _SupportTile(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy Policy',
                    subtitle: 'How we use your data',
                    onTap: () => _showInfoDialog(
                      context,
                      'Privacy Policy',
                      'Open this link in your browser:\n\n$_privacyUrl',
                    ),
                  ),
                  const _Line(),
                  _SupportTile(
                    icon: Icons.description_outlined,
                    title: 'Terms & Conditions',
                    subtitle: 'Rules & guidelines',
                    onTap: () => _showInfoDialog(
                      context,
                      'Terms & Conditions',
                      'Open this link in your browser:\n\n$_termsUrl',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Report bug
            _SectionTitle(title: 'Report'),
            _Card(
              child: Column(
                children: [
                  _SupportTile(
                    icon: Icons.bug_report_outlined,
                    title: 'Report a bug',
                    subtitle: 'Tell us what went wrong',
                    onTap: () => _showInfoDialog(
                      context,
                      'Report a bug',
                      'Please email $_supportEmail with:\n'
                          '- What you were doing\n'
                          '- Screenshot (if possible)\n'
                          '- Your device model\n'
                          '- App version (shown in Profile)\n',
                    ),
                  ),
                  const _Line(),
                  _SupportTile(
                    icon: Icons.feedback_outlined,
                    title: 'Send feedback',
                    subtitle: 'Help us improve UniMatch',
                    onTap: () => _showInfoDialog(
                      context,
                      'Send feedback',
                      'Please email $_supportEmail and write your suggestions.\n\nThank you!',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            Center(
              child: Text(
                'UniMatch Support',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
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
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Colors.grey.shade700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            blurRadius: 10,
            offset: Offset(0, 6),
            color: Color(0x14000000),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, thickness: 1, color: Colors.grey.shade100);
  }
}

class _SupportTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _SupportTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      leading: Container(
        height: 36,
        width: 36,
        decoration: BoxDecoration(
          color: const Color(0xFFE0EDFF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 18, color: const Color(0xFF2563EB)),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
      ),
      trailing: trailing ??
          const Icon(Icons.chevron_right_rounded, size: 20, color: Colors.grey),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class MemberLinkCodeCard extends StatelessWidget {
  const MemberLinkCodeCard({super.key, required this.code, this.onRegenerate});

  static const _strings = AppStrings();

  final String code;
  final VoidCallback? onRegenerate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.key_outlined, color: theme.colorScheme.primary),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    _strings.memberLinkCodeTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            _buildCode(context),

            const SizedBox(height: 12),

            _buildActions(context),

            const SizedBox(height: 12),

            Text(
              _strings.memberLinkCodeDescription,
              style: theme.textTheme.bodySmall,
            ),

            const SizedBox(height: 8),

            Text(
              _strings.memberLinkCodeValidity,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCode(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.primary),
      ),
      child: SelectableText(
        code,
        textAlign: TextAlign.center,
        style: theme.textTheme.headlineSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Row(
      children: [
        if (onRegenerate != null) ...[
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onRegenerate,
              icon: const Icon(Icons.refresh),
              label: Text(_strings.memberRegenerateCode),
            ),
          ),

          const SizedBox(width: 8),
        ],

        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _copyCode(context),
            icon: const Icon(Icons.copy_outlined),
            label: Text(_strings.memberCopyCode),
          ),
        ),
      ],
    );
  }

  Future<void> _copyCode(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: code));

    if (!context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(_strings.memberCodeCopied)));
  }
}

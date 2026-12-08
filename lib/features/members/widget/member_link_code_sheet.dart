import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/members/widget/registration/member_link_code_card.dart';
import 'package:gymtactx/features/members/model/member_link_code.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class MemberLinkCodeSheet extends StatefulWidget {
  const MemberLinkCodeSheet({
    super.key,
    required this.initialCode,
    required this.onRegenerate,
  });

  final MemberLinkCode? initialCode;
  final MemberLinkCode? Function() onRegenerate;

  static Future<void> show(
    BuildContext context, {
    required MemberLinkCode? initialCode,
    required MemberLinkCode? Function() onRegenerate,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) {
        return MemberLinkCodeSheet(
          initialCode: initialCode,
          onRegenerate: onRegenerate,
        );
      },
    );
  }

  @override
  State<MemberLinkCodeSheet> createState() => _MemberLinkCodeSheetState();
}

class _MemberLinkCodeSheetState extends State<MemberLinkCodeSheet> {
  static const _strings = AppStrings();

  late final ValueNotifier<MemberLinkCode?> _linkCode;

  @override
  void initState() {
    super.initState();

    _linkCode = ValueNotifier(widget.initialCode);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: ValueListenableBuilder<MemberLinkCode?>(
          valueListenable: _linkCode,
          builder: (context, code, child) {
            if (code == null || !code.isValid) {
              return _buildEmptyState(context, code);
            }

            return MemberLinkCodeCard(
              code: code.code,
              onRegenerate: _confirmRegenerate,
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, MemberLinkCode? code) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.key_outlined, size: 48, color: theme.colorScheme.primary),

        const SizedBox(height: 16),

        Text(
          code == null
              ? _strings.memberLinkCodeDescription
              : _strings.memberLinkCodeExpired,
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 20),

        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _regenerate,
            icon: const Icon(Icons.add),
            label: Text(_strings.memberGenerateLinkCode),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmRegenerate() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(_strings.memberRegenerateCodeTitle),
          content: Text(_strings.memberRegenerateCodeMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(_strings.memberRegenerateCode),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    _regenerate();
  }

  void _regenerate() {
    final code = widget.onRegenerate();

    if (code == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_strings.memberLinkCodeError)));

      return;
    }

    _linkCode.value = code;
  }

  @override
  void dispose() {
    _linkCode.dispose();
    super.dispose();
  }
}

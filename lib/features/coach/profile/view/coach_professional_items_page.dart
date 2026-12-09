import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/profile/model/coach_profile.dart';
import 'package:gymtactx/features/coach/profile/model/coach_professional_item.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class CoachProfessionalItemsPage extends StatelessWidget {
  const CoachProfessionalItemsPage({
    super.key,
    required this.type,
    required this.profile,
  });

  static const _strings = AppStrings();
  static const double _padding = 16;

  final CoachProfessionalItemType type;
  final ValueNotifier<CoachProfile> profile;

  bool get _isCertification => type == CoachProfessionalItemType.certification;

  String get _title => _isCertification
      ? _strings.coachCertifications
      : _strings.coachSpecialization;

  String get _addTitle => _isCertification
      ? _strings.coachAddCertification
      : _strings.coachAddSpecialization;

  IconData get _icon => _isCertification
      ? Icons.workspace_premium_outlined
      : Icons.fitness_center;

  List<CoachProfessionalItem> get _items => _isCertification
      ? profile.value.certifications
      : profile.value.specializations;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        actions: [
          IconButton(
            onPressed: () => _openEditor(context),
            tooltip: _addTitle,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: SafeArea(
        child: ValueListenableBuilder<CoachProfile>(
          valueListenable: profile,
          builder: (context, value, child) {
            final items = _items;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(_padding),
                  child: _buildAddButton(context),
                ),

                Expanded(
                  child: items.isEmpty
                      ? _buildEmptyState(context)
                      : ListView.separated(
                          padding: const EdgeInsets.all(_padding),
                          itemCount: items.length,
                          separatorBuilder: (context, index) {
                            return const SizedBox(height: 12);
                          },
                          itemBuilder: (context, index) {
                            final item = items[index];

                            return _buildItemCard(context, item);
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Yeni kayıt butonu

  Widget _buildAddButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: FilledButton.icon(
        onPressed: () => _openEditor(context),
        icon: const Icon(Icons.add),
        label: Text(_addTitle),
      ),
    );
  }

  // Ortak dinamik kart

  Widget _buildItemCard(BuildContext context, CoachProfessionalItem item) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      key: ValueKey(item.id),
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(_icon, color: colors.primary),
        title: Text(item.title),
        subtitle: item.issuer.isEmpty ? null : Text(item.issuer),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () => _openEditor(context, item: item),
              tooltip: _strings.coachEditProfessionalItem,
              icon: Icon(Icons.edit_outlined, color: colors.primary),
            ),
            IconButton(
              onPressed: () => _deleteItem(context, item),
              tooltip: _strings.coachDeleteProfessionalItem,
              icon: Icon(Icons.delete_outline, color: colors.error),
            ),
          ],
        ),
      ),
    );
  }

  // Boş liste

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _icon,
            size: 48,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),

          const SizedBox(height: 12),

          Text(_strings.coachProfessionalEmpty),
        ],
      ),
    );
  }

  // Ekleme ve düzenleme formu

  Future<void> _openEditor(
    BuildContext context, {
    CoachProfessionalItem? item,
  }) async {
    final formKey = GlobalKey<FormState>();

    String title = item?.title ?? '';
    String issuer = item?.issuer ?? '';

    final result = await showDialog<CoachProfessionalItem>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            item == null ? _addTitle : _strings.coachEditProfessionalItem,
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: title,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: _isCertification
                          ? _strings.coachCertificationName
                          : _strings.coachSpecializationName,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return _strings.coachProfileRequiredField;
                      }

                      return null;
                    },
                    onSaved: (value) {
                      title = value?.trim() ?? '';
                    },
                  ),

                  if (_isCertification) ...[
                    const SizedBox(height: 16),

                    TextFormField(
                      initialValue: issuer,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: _strings.coachCertificationIssuer,
                      ),
                      onSaved: (value) {
                        issuer = value?.trim() ?? '';
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(_strings.coachCancelAction),
            ),

            FilledButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) {
                  return;
                }

                formKey.currentState?.save();

                final result = CoachProfessionalItem(
                  id:
                      item?.id ??
                      'professional_${DateTime.now().microsecondsSinceEpoch}',
                  title: title,
                  issuer: _isCertification ? issuer : '',
                );

                Navigator.of(dialogContext).pop(result);
              },
              child: Text(_strings.coachProfessionalSave),
            ),
          ],
        );
      },
    );

    if (!context.mounted || result == null) return;

    final duplicate = _items.any(
      (existing) =>
          existing.id != result.id &&
          _normalize(existing.title) == _normalize(result.title) &&
          (!_isCertification ||
              _normalize(existing.issuer) == _normalize(result.issuer)),
    );

    if (duplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_strings.coachProfessionalDuplicate)),
      );

      return;
    }

    if (item != null && !_items.any((existing) => existing.id == item.id)) {
      return;
    }

    final updatedItems = item == null
        ? [..._items, result]
        : _items
              .map((existing) => existing.id == result.id ? result : existing)
              .toList();

    _updateItems(updatedItems);
  }

  // Kayıt silme

  Future<void> _deleteItem(
    BuildContext context,
    CoachProfessionalItem item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(_strings.coachDeleteProfessionalItem),
          content: Text(_strings.coachProfessionalDeleteConfirmation),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(_strings.coachCancelAction),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(_strings.coachConfirmDelete),
            ),
          ],
        );
      },
    );

    if (!context.mounted || confirmed != true) return;

    final updatedItems = _items
        .where((existing) => existing.id != item.id)
        .toList();

    _updateItems(updatedItems);
  }

  // Profil verilerini güncelle

  void _updateItems(List<CoachProfessionalItem> items) {
    profile.value = _isCertification
        ? profile.value.copyWith(certifications: items)
        : profile.value.copyWith(specializations: items);
  }

  String _normalize(String value) {
    return value.trim().replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
  }
}

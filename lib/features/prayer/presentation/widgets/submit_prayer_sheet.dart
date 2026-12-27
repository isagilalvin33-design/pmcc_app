import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/pmcc_colors.dart';
import '../../../../core/theme/pmcc_theme.dart';
import '../providers/prayer_providers.dart';

class SubmitPrayerSheet extends ConsumerStatefulWidget {
  const SubmitPrayerSheet({super.key});

  @override
  ConsumerState<SubmitPrayerSheet> createState() => _SubmitPrayerSheetState();
}

class _SubmitPrayerSheetState extends ConsumerState<SubmitPrayerSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _requestController = TextEditingController();

  String _selectedCategory = 'Healing';
  bool _isAnonymous = false;

  final List<String> _categories = [
    'Healing',
    'Deliverance',
    'Breakthrough',
    'Family',
    'Ministry',
    'General',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _requestController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    ref.read(prayerRequestsProvider.notifier).addPrayerRequest(
          authorName: _nameController.text.trim().isEmpty
              ? 'Watchman'
              : _nameController.text.trim(),
          isAnonymous: _isAnonymous,
          category: _selectedCategory,
          requestText: _requestController.text.trim(),
        );

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Your prayer request has been posted on the wall.'),
        backgroundColor: PMCCColors.brandPurple,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? PMCCColors.darkSurface : PMCCColors.cleanWhite,
        borderRadius: PMCCCorners.sheetRadius,
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.4),
                    borderRadius: PMCCCorners.badgeRadius,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    Icons.volunteer_activism_rounded,
                    color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Submit Prayer Request',
                    style: PMCCTypography.inspirational(
                      fontSize: 20,
                      color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Category Selector
              Text(
                'Category',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: PMCCColors.brandPurple,
                    backgroundColor: isDark ? PMCCColors.darkCard : PMCCColors.paleLavender,
                    shape: RoundedRectangleBorder(borderRadius: PMCCCorners.badgeRadius),
                    side: BorderSide(
                      color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight,
                      width: 1,
                    ),
                    labelStyle: TextStyle(
                      color: isSelected ? PMCCColors.cleanWhite : (isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12,
                    ),
                    onSelected: (val) {
                      if (val) setState(() => _selectedCategory = cat);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Name Field
              if (!_isAnonymous) ...[
                TextFormField(
                  controller: _nameController,
                  style: TextStyle(color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Your Name (e.g. Sis. Mary)',
                    labelStyle: TextStyle(color: isDark ? PMCCColors.softLavender : PMCCColors.textSecondary),
                    prefixIcon: Icon(Icons.person_outline_rounded, color: PMCCColors.brandPurple),
                    border: OutlineInputBorder(
                      borderRadius: PMCCCorners.inputRadius,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: PMCCCorners.inputRadius,
                      borderSide: BorderSide(color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight, width: 1),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Anonymous Switch
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Post Anonymously', style: TextStyle(color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary, fontWeight: FontWeight.w600)),
                subtitle: Text('Hide your name on the public prayer wall', style: TextStyle(color: isDark ? PMCCColors.textDarkMuted : PMCCColors.textSecondary, fontSize: 12)),
                value: _isAnonymous,
                activeTrackColor: PMCCColors.brandPurple,
                onChanged: (val) {
                  setState(() => _isAnonymous = val);
                },
              ),
              const SizedBox(height: 12),

              // Request Text
              TextFormField(
                controller: _requestController,
                maxLines: 4,
                style: TextStyle(color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Describe your prayer request...',
                  labelStyle: TextStyle(color: isDark ? PMCCColors.softLavender : PMCCColors.textSecondary),
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: PMCCCorners.inputRadius,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: PMCCCorners.inputRadius,
                    borderSide: BorderSide(color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight, width: 1),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter your prayer request details';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Submit Button
              ElevatedButton.icon(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: PMCCColors.brandPurple,
                  foregroundColor: PMCCColors.cleanWhite,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: PMCCCorners.buttonRadius,
                  ),
                ),
                icon: const Icon(Icons.send_rounded, size: 18, color: PMCCColors.cleanWhite),
                label: const Text(
                  'Post Prayer Request',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: PMCCColors.cleanWhite),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

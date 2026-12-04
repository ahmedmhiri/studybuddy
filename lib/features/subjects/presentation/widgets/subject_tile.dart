import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/subject.dart';

enum SubjectMenuAction { rename, delete }

class SubjectTile extends StatelessWidget {
  const SubjectTile({
    super.key,
    required this.subject,
    required this.onTap,
    required this.onMenu,
  });

  final Subject subject;
  final VoidCallback onTap;
  final ValueChanged<SubjectMenuAction> onMenu;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        leading: CircleAvatar(
          radius: 6,
          backgroundColor: Color(subject.colorValue),
        ),
        horizontalTitleGap: 12,
        title: Text(
          subject.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.serif(
            Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700, fontSize: 18),
          ),
        ),
        trailing: PopupMenuButton<SubjectMenuAction>(
          tooltip: 'Subject options',
          iconColor: AppColors.outline,
          onSelected: onMenu,
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: SubjectMenuAction.rename,
              child: Text('Rename'),
            ),
            PopupMenuItem(
              value: SubjectMenuAction.delete,
              child: Text('Delete'),
            ),
          ],
        ),
      ),
    );
  }
}

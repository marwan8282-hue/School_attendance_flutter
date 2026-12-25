import 'package:flutter/material.dart';
import '../app_controller.dart';
import '../l10n.dart';

Future<void> openLanguageDialog(
  BuildContext context,
  AppController c,
  VoidCallback refresh,
) async {
  final lang = c.settings.languageCode;
  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(tr(lang, 'language')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text('English'),
            trailing: lang == 'en' ? const Icon(Icons.check) : null,
            onTap: () async {
              await c.setLanguage('en');
              if (ctx.mounted) Navigator.of(ctx).pop();
              refresh();
            },
          ),
          ListTile(
            title: const Text('العربية'),
            trailing: lang == 'ar' ? const Icon(Icons.check) : null,
            onTap: () async {
              await c.setLanguage('ar');
              if (ctx.mounted) Navigator.of(ctx).pop();
              refresh();
            },
          ),
          ListTile(
            title: const Text('한국어'),
            trailing: lang == 'ko' ? const Icon(Icons.check) : null,
            onTap: () async {
              await c.setLanguage('ko');
              if (ctx.mounted) Navigator.of(ctx).pop();
              refresh();
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(tr(lang, 'close')),
        ),
      ],
    ),
  );
}

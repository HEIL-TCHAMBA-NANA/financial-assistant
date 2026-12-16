import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/profile/application/profile_service.dart';
import 'package:financial_assistant/features/profile/domain/profile.dart';

/// Service du profil, fourni par la couche `app` (ou un test).
final profileServiceProvider = Provider<ProfileService>(
  (ref) => throw UnimplementedError('profileServiceProvider non fourni'),
);

final profileProvider = FutureProvider<Profile>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(profileServiceProvider).profile(owner);
});

String _message(Object e) => switch (e) {
  ProfileException(code: ProfileErrorCode.invalidName) =>
    'Le nom doit contenir de 1 à 60 caractères, sur une seule ligne.',
  ProfileException(code: ProfileErrorCode.unsupportedCurrency) =>
    'Cette devise n\'est pas encore prise en charge. L\'application utilise '
        'le franc CFA (XAF).',
  _ => 'Une erreur est survenue. Rien n\'a été modifié.',
};

/// Profil et préférences (US-017, US-018, US-022). Une préférence modifiée
/// s'applique pour la suite : l'historique n'est jamais réécrit.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _rename(BuildContext context, WidgetRef ref, Profile p) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => TextPromptDialog(
        title: 'Votre nom',
        label: 'Nom',
        helper: 'Gardé dans la base chiffrée de ce téléphone.',
        initialText: p.displayName ?? '',
        maxLength: Profile.maxNameChars,
        singleLine: true,
        confirmLabel: 'Enregistrer',
      ),
    );
    if (name == null || !context.mounted) return;
    try {
      final owner = await ref.read(ownerProvider.future);
      await ref
          .read(profileServiceProvider)
          .save(ownerId: owner, displayName: name, currency: p.currency);
      ref.read(dataRevisionProvider.notifier).bump();
      if (context.mounted) showMessage(context, 'Profil enregistré.');
    } on Exception catch (e) {
      if (context.mounted) showMessage(context, _message(e));
    }
  }

  Future<void> _currency(BuildContext context, Profile p) async {
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Devise'),
        children: [
          for (final (code, label) in const [
            ('XAF', 'Franc CFA (XAF)'),
            ('EUR', 'Euro (EUR)'),
            ('USD', 'Dollar américain (USD)'),
          ])
            ListTile(
              key: Key('currency-$code'),
              title: Text(label),
              subtitle: code == Profile.supportedCurrency
                  ? null
                  : const Text('Pas encore prise en charge'),
              trailing: code == p.currency ? const Icon(Icons.check) : null,
              onTap: () => Navigator.of(context).pop(code),
            ),
        ],
      ),
    );
    if (picked == null || picked == p.currency || !context.mounted) return;
    showMessage(
      context,
      _message(const ProfileException(ProfileErrorCode.unsupportedCurrency)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Profil et préférences')),
    body: ref
        .watch(profileProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(_message(e))),
          data: (p) => ListView(
            children: [
              ListTile(
                key: const Key('profile-name'),
                leading: const Icon(Icons.person_outline),
                title: const Text('Nom'),
                subtitle: Text(p.displayName ?? 'Non renseigné'),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () => _rename(context, ref, p),
              ),
              ListTile(
                key: const Key('profile-currency'),
                leading: const Icon(Icons.payments_outlined),
                title: const Text('Devise'),
                subtitle: const Text('Franc CFA (XAF)'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _currency(context, p),
              ),
              const Divider(),
              const ListTile(
                title: Text('Préférences'),
                subtitle: Text(
                  'Un changement s\'applique pour la suite. Le passé n\'est '
                  'jamais réécrit.',
                ),
              ),
              for (final (icon, title, route) in const [
                (Icons.event_repeat, 'Jour de début du cycle', '/cycle'),
                (
                  Icons.notifications_outlined,
                  'Budget et seuils d\'alerte',
                  '/cycle/plan',
                ),
                (
                  Icons.pie_chart_outline,
                  'Répartition des revenus',
                  '/envelopes/policy',
                ),
                (Icons.category_outlined, 'Catégories', '/categories'),
                (Icons.tune, 'Alertes et rappels', '/alerts/settings'),
              ])
                ListTile(
                  leading: Icon(icon),
                  title: Text(title),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(route),
                ),
            ],
          ),
        ),
  );
}

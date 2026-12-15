/// Nature d'une catégorie : métadonnée indépendante des comptes et des
/// enveloppes (ADR-050).
enum CategoryKind {
  income('INCOME'),
  expense('EXPENSE');

  const CategoryKind(this.code);

  final String code;

  static CategoryKind fromCode(String code) =>
      values.firstWhere((k) => k.code == code);
}

final class Category {
  const Category({
    required this.id,
    required this.kind,
    required this.label,
    required this.isDefault,
    required this.archived,
    this.essential = false,
  });

  final String id;
  final CategoryKind kind;

  /// Libellé Unicode conservé tel que saisi (ADR-070).
  final String label;
  final bool isDefault;
  final bool archived;

  /// Dépense essentielle (DM-04) ; toujours faux pour un revenu.
  final bool essential;
}

/// Catégories proposées à la première ouverture (décision du 6 décembre
/// 2026), toutes personnalisables. La dîme est une catégorie de dépense ;
/// son enveloppe relève de V0.2.
const defaultIncomeCategories = [
  'Salaire',
  'Cours de soutien',
  'Développement informatique',
  'Prestations',
  'Activités commerciales',
  'Dons reçus',
  'Autres revenus',
];

const defaultExpenseCategories = [
  'Transport',
  'Alimentation',
  'Internet et communication',
  'Études',
  'Formation et certification',
  'Santé',
  'Hygiène',
  'Vêtements',
  'Logement',
  'Abonnements',
  'Équipements informatiques',
  'Soutien familial',
  'Cadeaux',
  'Aide et solidarité',
  'Dîme',
  'Loisirs',
  'Frais financiers',
  'Autres dépenses',
];

/// Dépenses essentielles proposées au départ (DM-04, validé par le
/// propriétaire) ; « Études » couvre la scolarité. Modifiable ensuite.
const defaultEssentialCategories = [
  'Alimentation',
  'Transport',
  'Logement',
  'Santé',
  'Études',
];

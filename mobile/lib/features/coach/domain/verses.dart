/// Versets de la méthode (FINANCIAL_METHODOLOGY), texte Louis Segond 1910,
/// domaine public. Facultatifs (DM-19) ; [context] situe la lecture, sans
/// promesse de richesse.
typedef Verse = ({String reference, String text, String context});

const verses = <Verse>[
  (
    reference: 'Luc 14:28',
    text:
        'Car, lequel de vous, s\'il veut bâtir une tour, ne s\'assied '
        'd\'abord pour calculer la dépense et voir s\'il a de quoi la '
        'terminer…',
    context: 'Compter avant de commencer.',
  ),
  (
    reference: 'Luc 16:10',
    text:
        'Celui qui est fidèle dans les moindres choses l\'est aussi dans les '
        'grandes, et celui qui est injuste dans les moindres choses l\'est '
        'aussi dans les grandes.',
    context: 'Les petites habitudes comptent.',
  ),
  (
    reference: 'Proverbes 21:20',
    text:
        'De précieux trésors et de l\'huile sont dans la demeure du sage ; '
        'Mais l\'homme insensé les engloutit.',
    context: 'Garder une part plutôt que tout dépenser.',
  ),
  (
    reference: 'Proverbes 22:3',
    text:
        'L\'homme prudent voit le mal et se cache, Mais les simples avancent '
        'et sont punis.',
    context: 'Prévoir les périodes difficiles.',
  ),
  (
    reference: 'Proverbes 25:28',
    text:
        'Comme une ville forcée et sans murailles, Ainsi est l\'homme qui '
        'n\'est pas maître de lui-même.',
    context: 'Prendre le temps de décider.',
  ),
  (
    reference: '2 Corinthiens 8:12',
    text:
        'La bonne volonté, quand elle existe, est agréable en raison de ce '
        'qu\'elle peut avoir à sa disposition, et non de ce qu\'elle n\'a '
        'pas.',
    context: 'Donner selon ses moyens, sans s\'endetter.',
  ),
  (
    reference: '2 Corinthiens 9:7',
    text:
        'Que chacun donne comme il l\'a résolu en son cœur, sans tristesse '
        'ni contrainte ; car Dieu aime celui qui donne avec joie.',
    context: 'Le don reste un choix libre.',
  ),
  (
    reference: '1 Timothée 5:8',
    text:
        'Si quelqu\'un n\'a pas soin des siens, et principalement de ceux de '
        'sa famille, il a renié la foi, et il est pire qu\'un infidèle.',
    context: 'Les besoins de la famille font partie du budget.',
  ),
  (
    reference: '1 Timothée 6:10',
    text:
        'Car l\'amour de l\'argent est une racine de tous les maux ; et '
        'quelques-uns, en étant possédés, se sont égarés loin de la foi, et '
        'se sont jetés eux-mêmes dans bien des tourments.',
    context: 'L\'argent est un moyen, pas un but.',
  ),
];

/// Messages des refus de sauvegarde et de restauration (aucun détail
/// technique sensible). Dans tous les cas, la base courante est intacte.
String backupMessage(String? code) => switch (code) {
  'NO_CONFIRMED_RECOVERY_KEY' =>
    'Notez et confirmez d\'abord votre clé de récupération : sans elle, une '
        'sauvegarde serait inutilisable.',
  'BACKUP_FAILED' =>
    'La sauvegarde n\'a pas pu être créée ou vérifiée. Rien n\'a été modifié.',
  'BACKUP_UNREADABLE' =>
    'Clé de récupération incorrecte, ou fichier endommagé. Rien n\'a été '
        'modifié.',
  'NOT_A_BACKUP' =>
    'Ce fichier n\'est pas une sauvegarde de Financial Assistant.',
  'BACKUP_WRONG_ENVIRONMENT' =>
    'Cette sauvegarde vient d\'une autre version (développement ou '
        'production) : elle ne peut pas être restaurée ici.',
  'BACKUP_TOO_NEW' =>
    'Cette sauvegarde vient d\'une version plus récente de l\'application. '
        'Mettez l\'application à jour, puis réessayez.',
  'BACKUP_CORRUPTED' =>
    'La sauvegarde est endommagée ou incohérente : elle est refusée. Rien '
        'n\'a été modifié.',
  'RESTORE_FAILED' =>
    'La restauration n\'a pas pu être terminée. Les données actuelles sont '
        'intactes.',
  'KEY_UNREADABLE' =>
    'Le magasin de clés Android ne répond pas. Redémarrez le téléphone, puis '
        'réessayez. Rien n\'a été modifié.',
  'COPY_PROTECTED' =>
    'Cette copie est protégée : elle ne peut pas être supprimée.',
  'COPY_NOT_FOUND' => 'Cette copie n\'existe plus.',
  'DELETE_FAILED' => 'La copie n\'a pas pu être supprimée.',
  'AUTH_FAILED' => 'Authentification annulée ou refusée.',
  'NO_FILE' => 'Choisissez d\'abord le fichier de sauvegarde.',
  _ => 'Opération impossible. Rien n\'a été modifié.',
};

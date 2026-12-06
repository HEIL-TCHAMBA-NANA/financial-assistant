import 'package:financial_assistant/features/wallets/domain/wallet_error.dart';

/// Règles des textes libres (ADR-070) : Unicode accepté et conservé tel
/// que saisi (aucune normalisation, aucun rognage enregistré).
const maxLabelChars = 60;
const maxNoteChars = 280;

/// Libellé : non vide hors espaces, 1 à 60 caractères (points de code),
/// sans caractère de contrôle ni substitut isolé.
void checkLabel(String label) {
  if (label.trim().isEmpty ||
      label.runes.length > maxLabelChars ||
      !_isValidText(label, allowNewlines: false)) {
    throw const WalletException(WalletErrorCode.invalidLabel);
  }
}

/// Note facultative : au plus 280 caractères, retours à la ligne permis.
void checkNote(String? note) {
  if (note == null) return;
  if (note.runes.length > maxNoteChars ||
      !_isValidText(note, allowNewlines: true)) {
    throw const WalletException(WalletErrorCode.invalidNote);
  }
}

bool _isValidText(String s, {required bool allowNewlines}) {
  final units = s.codeUnits;
  for (var i = 0; i < units.length; i++) {
    final u = units[i];
    if (u >= 0xD800 && u <= 0xDBFF) {
      if (i + 1 >= units.length ||
          units[i + 1] < 0xDC00 ||
          units[i + 1] > 0xDFFF) {
        return false;
      }
      i++;
      continue;
    }
    if (u >= 0xDC00 && u <= 0xDFFF) return false;
    if (u == 0x7F) return false;
    if (u < 0x20 && !(allowNewlines && u == 0x0A)) return false;
  }
  return true;
}

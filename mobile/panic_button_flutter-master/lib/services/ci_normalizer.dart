/// Canonical representation used for citizen ID comparisons and storage.
/// Dots and whitespace are presentation separators, not part of the ID.
String normalizeParaguayanCi(String value) =>
    value.replaceAll('.', '').replaceAll(RegExp(r'\s+'), '').trim();

/// Canonical representation used when matching a citizen email address.
String normalizeCitizenEmail(String value) => value.trim().toLowerCase();

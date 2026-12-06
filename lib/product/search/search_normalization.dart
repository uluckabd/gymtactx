final _whitespacePattern = RegExp(r'\s+');

String normalizeSearch(String value, {bool trim = true}) =>
    (trim ? value.trim() : value).toLowerCase();

String normalizeIndexedSearch(String value) {
  return value
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase()
      .replaceAll('ı', 'i')
      .replaceAll('ğ', 'g')
      .replaceAll('ü', 'u')
      .replaceAll('ş', 's')
      .replaceAll('ö', 'o')
      .replaceAll('ç', 'c')
      .replaceAll(_whitespacePattern, ' ')
      .trim();
}

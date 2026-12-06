String _normalizeDecimal(String value) => value.replaceAll(',', '.');

double parseDecimalInput(String value) =>
    double.parse(_normalizeDecimal(value));

double? tryParseDecimalInput(String value) =>
    double.tryParse(_normalizeDecimal(value));

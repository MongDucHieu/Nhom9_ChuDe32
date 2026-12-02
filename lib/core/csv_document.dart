String encodeCsvDocument(List<List<String>> rows) {
  String encode(String value) => '"${value.replaceAll('"', '""')}"';
  return '\uFEFF${rows.map((row) => row.map(encode).join(',')).join('\r\n')}';
}

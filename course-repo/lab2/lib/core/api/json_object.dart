class JsonObject {
  const JsonObject(this._fields, [this.path = '']);

  final Map<String, dynamic> _fields;
  final String path;

  T read<T>(String key) {
    final value = _fields[key];
    if (value is T) return value;
    throw FormatException('$path$key: expected $T');
  }

  JsonObject object(String key) =>
      JsonObject(read<Map<String, dynamic>>(key), '$path$key.');
}

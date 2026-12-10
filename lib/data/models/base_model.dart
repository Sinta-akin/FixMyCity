// FixMyStreet — Data Models base
// ponytail: mixin-style base with map serialization, no UI imports

import 'dart:convert';

mixin BaseModel<T> {
  Map<String, dynamic> toMap();
  String toJson() => jsonEncode(toMap());
  T fromMap(Map<String, dynamic> map) => throw UnimplementedError();
}

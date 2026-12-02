import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';

class DocumentSnapshot<T> {
  final String id;
  final T? _data;

  const DocumentSnapshot(this.id, this._data);

  bool get exists => _data != null;

  T? data() => _data;
}

class QueryDocumentSnapshot<T> extends DocumentSnapshot<T> {
  const QueryDocumentSnapshot(super.id, T super.data);

  @override
  T data() => super.data() as T;
}

class QuerySnapshot<T> {
  final List<QueryDocumentSnapshot<T>> docs;

  const QuerySnapshot(this.docs);
}

class DocumentReference<T> {
  final CollectionReference<T> _collection;
  final String id;

  const DocumentReference(this._collection, this.id);

  Future<void> set(T data) async {
    await _collection._setDoc(id, data);
  }

  Future<void> delete() async {
    await _collection._deleteDoc(id);
  }
}

class CollectionReference<T> {
  final String path;
  final Map<String, Map<String, dynamic>> _store;
  final int Function() _nextId;

  CollectionReference._(
    this.path,
    this._store,
    this._nextId,
  );

  String get _baseUrl {
    final projectId = Firebase.app.options.projectId;
    return 'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents/$path';
  }

  String _urlWithKey([String? docId]) {
    final apiKey = Firebase.app.options.apiKey;
    final target = docId != null ? '$_baseUrl/$docId' : _baseUrl;
    return '$target?key=$apiKey';
  }

  Map<String, String> _buildHeaders({bool json = false}) {
    final headers = <String, String>{};
    if (json) {
      headers['Content-Type'] = 'application/json';
    }
    final token = Firebase.authToken;
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// Executa requisição à API REST v1 do Firestore com repetição automática em
  /// falhas transitórias e renovação transparente do JWT em caso de HTTP 401.
  Future<FirebaseHttpResponse> _requestWithRetry(
    String method,
    String url, {
    bool json = false,
    String? body,
  }) async {
    FirebaseHttpResponse res;
    try {
      res = await firebaseHttpRequest(
        method,
        url,
        headers: _buildHeaders(json: json),
        body: body,
      );
    } catch (_) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      res = await firebaseHttpRequest(
        method,
        url,
        headers: _buildHeaders(json: json),
        body: body,
      );
    }

    if (res.statusCode == 401 && Firebase.onRefreshAuthToken != null) {
      await Firebase.onRefreshAuthToken!.call();
      res = await firebaseHttpRequest(
        method,
        url,
        headers: _buildHeaders(json: json),
        body: body,
      );
    }

    return res;
  }

  Map<String, dynamic> _encodeValue(dynamic value) {
    if (value is int) {
      return {'integerValue': value.toString()};
    }
    if (value is double) {
      return {'doubleValue': value};
    }
    if (value is bool) {
      return {'booleanValue': value};
    }
    if (value is List) {
      return {
        'arrayValue': {
          'values': value.map(_encodeValue).toList(),
        },
      };
    }
    return {'stringValue': value.toString()};
  }

  dynamic _decodeValue(Map<String, dynamic> val) {
    if (val.containsKey('integerValue')) {
      return int.tryParse(val['integerValue'].toString()) ??
          val['integerValue'];
    }
    if (val.containsKey('stringValue')) {
      return val['stringValue'].toString();
    }
    if (val.containsKey('doubleValue')) {
      final raw = val['doubleValue'];
      return raw is num ? raw.toDouble() : double.tryParse(raw.toString());
    }
    if (val.containsKey('booleanValue')) {
      return val['booleanValue'] == true;
    }
    if (val.containsKey('arrayValue')) {
      final arrayMap = val['arrayValue'] as Map<String, dynamic>?;
      final values = arrayMap?['values'] as List<dynamic>? ?? [];
      return values
          .whereType<Map<String, dynamic>>()
          .map(_decodeValue)
          .toList();
    }
    return null;
  }

  Map<String, dynamic> _encodeFirestoreDoc(Map<String, dynamic> map) {
    final fields = <String, dynamic>{};
    map.forEach((key, value) {
      if (value != null) {
        fields[key] = _encodeValue(value);
      }
    });
    return {'fields': fields};
  }

  Map<String, dynamic> _decodeFirestoreDoc(
    Map<String, dynamic> docJson,
    String fallbackId,
  ) {
    final result = <String, dynamic>{};
    final fields = docJson['fields'] as Map<String, dynamic>?;
    if (fields != null) {
      fields.forEach((key, val) {
        if (val is Map<String, dynamic>) {
          result[key] = _decodeValue(val);
        }
      });
    }
    result['id'] ??= fallbackId;
    return result;
  }

  DocumentReference<Map<String, dynamic>> doc([String? id]) {
    final docId = (id != null && id.isNotEmpty) ? id : _nextId().toString();
    return DocumentReference<Map<String, dynamic>>(
      this as CollectionReference<Map<String, dynamic>>,
      docId,
    );
  }

  Future<void> _setDoc(String id, T data) async {
    final map = Map<String, dynamic>.from(data as Map);
    map['id'] = id;
    _store[id] = map;

    final res = await _requestWithRetry(
      'PATCH',
      _urlWithKey(id),
      json: true,
      body: jsonEncode(_encodeFirestoreDoc(map)),
    );
    if (res.statusCode >= 400) {
      throw StateError('Firestore HTTP ${res.statusCode}: ${res.body}');
    }
  }

  Future<void> _deleteDoc(String id) async {
    _store.remove(id);
    final res = await _requestWithRetry(
      'DELETE',
      _urlWithKey(id),
    );
    if (res.statusCode >= 400 && res.statusCode != 404) {
      throw StateError('Firestore HTTP ${res.statusCode}: ${res.body}');
    }
  }

  Future<QuerySnapshot<Map<String, dynamic>>> get() async {
    final res = await _requestWithRetry(
      'GET',
      _urlWithKey(),
    );
    if (res.statusCode == 200) {
      _store.clear();
      if (res.body.isNotEmpty) {
        final decoded = jsonDecode(res.body) as Map<String, dynamic>;
        final documents = decoded['documents'] as List<dynamic>?;
        if (documents != null) {
          for (final rawDoc in documents) {
            final docMap = rawDoc as Map<String, dynamic>;
            final fullName = (docMap['name'] ?? '').toString();
            final docId = fullName.split('/').last;
            final data = _decodeFirestoreDoc(docMap, docId);
            _store[docId] = data;
          }
        }
      }
      return _buildSnapshot();
    }
    throw StateError('Firestore HTTP ${res.statusCode}: ${res.body}');
  }

  QuerySnapshot<Map<String, dynamic>> _buildSnapshot() {
    final docs = _store.entries
        .map(
          (e) => QueryDocumentSnapshot<Map<String, dynamic>>(
            e.key,
            Map<String, dynamic>.from(e.value),
          ),
        )
        .toList();
    return QuerySnapshot<Map<String, dynamic>>(docs);
  }
}

class FirebaseFirestore {
  static final FirebaseFirestore instance = FirebaseFirestore._();

  FirebaseFirestore._();

  final Map<String, Map<String, Map<String, dynamic>>> _collections = {};
  final Map<String, int> _counters = {};

  CollectionReference<Map<String, dynamic>> collection(String collectionPath) {
    final store = _collections.putIfAbsent(collectionPath, () => {});
    _counters.putIfAbsent(collectionPath, () => store.length);
    return CollectionReference<Map<String, dynamic>>._(
      collectionPath,
      store,
      () => _counters[collectionPath] = (_counters[collectionPath] ?? 0) + 1,
    );
  }
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_me_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const DeleteMeRequestConfirmEnum _$deleteMeRequestConfirmEnum_DELETE =
    const DeleteMeRequestConfirmEnum._('DELETE');
const DeleteMeRequestConfirmEnum
_$deleteMeRequestConfirmEnum_unknownDefaultOpenApi =
    const DeleteMeRequestConfirmEnum._('unknownDefaultOpenApi');

DeleteMeRequestConfirmEnum _$deleteMeRequestConfirmEnumValueOf(String name) {
  switch (name) {
    case 'DELETE':
      return _$deleteMeRequestConfirmEnum_DELETE;
    case 'unknownDefaultOpenApi':
      return _$deleteMeRequestConfirmEnum_unknownDefaultOpenApi;
    default:
      return _$deleteMeRequestConfirmEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<DeleteMeRequestConfirmEnum> _$deleteMeRequestConfirmEnumValues =
    BuiltSet<DeleteMeRequestConfirmEnum>(const <DeleteMeRequestConfirmEnum>[
      _$deleteMeRequestConfirmEnum_DELETE,
      _$deleteMeRequestConfirmEnum_unknownDefaultOpenApi,
    ]);

Serializer<DeleteMeRequestConfirmEnum> _$deleteMeRequestConfirmEnumSerializer =
    _$DeleteMeRequestConfirmEnumSerializer();

class _$DeleteMeRequestConfirmEnumSerializer
    implements PrimitiveSerializer<DeleteMeRequestConfirmEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'DELETE': 'DELETE',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'DELETE': 'DELETE',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[DeleteMeRequestConfirmEnum];
  @override
  final String wireName = 'DeleteMeRequestConfirmEnum';

  @override
  Object serialize(
    Serializers serializers,
    DeleteMeRequestConfirmEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  DeleteMeRequestConfirmEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => DeleteMeRequestConfirmEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$DeleteMeRequest extends DeleteMeRequest {
  @override
  final DeleteMeRequestConfirmEnum confirm;
  @override
  final bool? withoutHandover;

  factory _$DeleteMeRequest([void Function(DeleteMeRequestBuilder)? updates]) =>
      (DeleteMeRequestBuilder()..update(updates))._build();

  _$DeleteMeRequest._({required this.confirm, this.withoutHandover})
    : super._();
  @override
  DeleteMeRequest rebuild(void Function(DeleteMeRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DeleteMeRequestBuilder toBuilder() => DeleteMeRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DeleteMeRequest &&
        confirm == other.confirm &&
        withoutHandover == other.withoutHandover;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, confirm.hashCode);
    _$hash = $jc(_$hash, withoutHandover.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DeleteMeRequest')
          ..add('confirm', confirm)
          ..add('withoutHandover', withoutHandover))
        .toString();
  }
}

class DeleteMeRequestBuilder
    implements Builder<DeleteMeRequest, DeleteMeRequestBuilder> {
  _$DeleteMeRequest? _$v;

  DeleteMeRequestConfirmEnum? _confirm;
  DeleteMeRequestConfirmEnum? get confirm => _$this._confirm;
  set confirm(DeleteMeRequestConfirmEnum? confirm) => _$this._confirm = confirm;

  bool? _withoutHandover;
  bool? get withoutHandover => _$this._withoutHandover;
  set withoutHandover(bool? withoutHandover) =>
      _$this._withoutHandover = withoutHandover;

  DeleteMeRequestBuilder() {
    DeleteMeRequest._defaults(this);
  }

  DeleteMeRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _confirm = $v.confirm;
      _withoutHandover = $v.withoutHandover;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DeleteMeRequest other) {
    _$v = other as _$DeleteMeRequest;
  }

  @override
  void update(void Function(DeleteMeRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DeleteMeRequest build() => _build();

  _$DeleteMeRequest _build() {
    final _$result =
        _$v ??
        _$DeleteMeRequest._(
          confirm: BuiltValueNullFieldError.checkNotNull(
            confirm,
            r'DeleteMeRequest',
            'confirm',
          ),
          withoutHandover: withoutHandover,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

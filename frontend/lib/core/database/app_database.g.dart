// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalUsersTable extends LocalUsers
    with TableInfo<$LocalUsersTable, LocalUser> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalUsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fullNameMeta =
      const VerificationMeta('fullName');
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
      'full_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _localRevisionMeta =
      const VerificationMeta('localRevision');
  @override
  late final GeneratedColumn<int> localRevision = GeneratedColumn<int>(
      'local_revision', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('SYNCED'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        fullName,
        email,
        phone,
        version,
        localRevision,
        syncStatus,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_users';
  @override
  VerificationContext validateIntegrity(Insertable<LocalUser> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('full_name')) {
      context.handle(_fullNameMeta,
          fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta));
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('local_revision')) {
      context.handle(
          _localRevisionMeta,
          localRevision.isAcceptableOrUnknown(
              data['local_revision']!, _localRevisionMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalUser map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalUser(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      fullName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}full_name'])!,
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email']),
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      localRevision: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}local_revision'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LocalUsersTable createAlias(String alias) {
    return $LocalUsersTable(attachedDatabase, alias);
  }
}

class LocalUser extends DataClass implements Insertable<LocalUser> {
  final String id;
  final String fullName;
  final String? email;
  final String? phone;
  final int version;
  final int localRevision;
  final String syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  const LocalUser(
      {required this.id,
      required this.fullName,
      this.email,
      this.phone,
      required this.version,
      required this.localRevision,
      required this.syncStatus,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['full_name'] = Variable<String>(fullName);
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['version'] = Variable<int>(version);
    map['local_revision'] = Variable<int>(localRevision);
    map['sync_status'] = Variable<String>(syncStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalUsersCompanion toCompanion(bool nullToAbsent) {
    return LocalUsersCompanion(
      id: Value(id),
      fullName: Value(fullName),
      email:
          email == null && nullToAbsent ? const Value.absent() : Value(email),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      version: Value(version),
      localRevision: Value(localRevision),
      syncStatus: Value(syncStatus),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalUser.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalUser(
      id: serializer.fromJson<String>(json['id']),
      fullName: serializer.fromJson<String>(json['fullName']),
      email: serializer.fromJson<String?>(json['email']),
      phone: serializer.fromJson<String?>(json['phone']),
      version: serializer.fromJson<int>(json['version']),
      localRevision: serializer.fromJson<int>(json['localRevision']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fullName': serializer.toJson<String>(fullName),
      'email': serializer.toJson<String?>(email),
      'phone': serializer.toJson<String?>(phone),
      'version': serializer.toJson<int>(version),
      'localRevision': serializer.toJson<int>(localRevision),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LocalUser copyWith(
          {String? id,
          String? fullName,
          Value<String?> email = const Value.absent(),
          Value<String?> phone = const Value.absent(),
          int? version,
          int? localRevision,
          String? syncStatus,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      LocalUser(
        id: id ?? this.id,
        fullName: fullName ?? this.fullName,
        email: email.present ? email.value : this.email,
        phone: phone.present ? phone.value : this.phone,
        version: version ?? this.version,
        localRevision: localRevision ?? this.localRevision,
        syncStatus: syncStatus ?? this.syncStatus,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  LocalUser copyWithCompanion(LocalUsersCompanion data) {
    return LocalUser(
      id: data.id.present ? data.id.value : this.id,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      email: data.email.present ? data.email.value : this.email,
      phone: data.phone.present ? data.phone.value : this.phone,
      version: data.version.present ? data.version.value : this.version,
      localRevision: data.localRevision.present
          ? data.localRevision.value
          : this.localRevision,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalUser(')
          ..write('id: $id, ')
          ..write('fullName: $fullName, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fullName, email, phone, version,
      localRevision, syncStatus, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalUser &&
          other.id == this.id &&
          other.fullName == this.fullName &&
          other.email == this.email &&
          other.phone == this.phone &&
          other.version == this.version &&
          other.localRevision == this.localRevision &&
          other.syncStatus == this.syncStatus &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LocalUsersCompanion extends UpdateCompanion<LocalUser> {
  final Value<String> id;
  final Value<String> fullName;
  final Value<String?> email;
  final Value<String?> phone;
  final Value<int> version;
  final Value<int> localRevision;
  final Value<String> syncStatus;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LocalUsersCompanion({
    this.id = const Value.absent(),
    this.fullName = const Value.absent(),
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalUsersCompanion.insert({
    required String id,
    required String fullName,
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        fullName = Value(fullName);
  static Insertable<LocalUser> custom({
    Expression<String>? id,
    Expression<String>? fullName,
    Expression<String>? email,
    Expression<String>? phone,
    Expression<int>? version,
    Expression<int>? localRevision,
    Expression<String>? syncStatus,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fullName != null) 'full_name': fullName,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
      if (version != null) 'version': version,
      if (localRevision != null) 'local_revision': localRevision,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalUsersCompanion copyWith(
      {Value<String>? id,
      Value<String>? fullName,
      Value<String?>? email,
      Value<String?>? phone,
      Value<int>? version,
      Value<int>? localRevision,
      Value<String>? syncStatus,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return LocalUsersCompanion(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      version: version ?? this.version,
      localRevision: localRevision ?? this.localRevision,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (localRevision.present) {
      map['local_revision'] = Variable<int>(localRevision.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalUsersCompanion(')
          ..write('id: $id, ')
          ..write('fullName: $fullName, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalBusinessesTable extends LocalBusinesses
    with TableInfo<$LocalBusinessesTable, LocalBusinessesData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalBusinessesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ownerIdMeta =
      const VerificationMeta('ownerId');
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
      'owner_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('RETAIL'));
  static const VerificationMeta _isGstEnabledMeta =
      const VerificationMeta('isGstEnabled');
  @override
  late final GeneratedColumn<bool> isGstEnabled = GeneratedColumn<bool>(
      'is_gst_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_gst_enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _gstinMeta = const VerificationMeta('gstin');
  @override
  late final GeneratedColumn<String> gstin = GeneratedColumn<String>(
      'gstin', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _stateCodeMeta =
      const VerificationMeta('stateCode');
  @override
  late final GeneratedColumn<String> stateCode = GeneratedColumn<String>(
      'state_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _invoicePrefixMeta =
      const VerificationMeta('invoicePrefix');
  @override
  late final GeneratedColumn<String> invoicePrefix = GeneratedColumn<String>(
      'invoice_prefix', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('INV'));
  static const VerificationMeta _registrationTypeMeta =
      const VerificationMeta('registrationType');
  @override
  late final GeneratedColumn<String> registrationType = GeneratedColumn<String>(
      'registration_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('UNREGISTERED'));
  static const VerificationMeta _addressLine1Meta =
      const VerificationMeta('addressLine1');
  @override
  late final GeneratedColumn<String> addressLine1 = GeneratedColumn<String>(
      'address_line1', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
      'city', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _stateNameMeta =
      const VerificationMeta('stateName');
  @override
  late final GeneratedColumn<String> stateName = GeneratedColumn<String>(
      'state_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _bankNameMeta =
      const VerificationMeta('bankName');
  @override
  late final GeneratedColumn<String> bankName = GeneratedColumn<String>(
      'bank_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _bankAccountNumberMeta =
      const VerificationMeta('bankAccountNumber');
  @override
  late final GeneratedColumn<String> bankAccountNumber =
      GeneratedColumn<String>('bank_account_number', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _bankIfscMeta =
      const VerificationMeta('bankIfsc');
  @override
  late final GeneratedColumn<String> bankIfsc = GeneratedColumn<String>(
      'bank_ifsc', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _upiIdMeta = const VerificationMeta('upiId');
  @override
  late final GeneratedColumn<String> upiId = GeneratedColumn<String>(
      'upi_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
      'role', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('OWNER'));
  static const VerificationMeta _permissionsJsonMeta =
      const VerificationMeta('permissionsJson');
  @override
  late final GeneratedColumn<String> permissionsJson = GeneratedColumn<String>(
      'permissions_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _reservedPrefixMeta =
      const VerificationMeta('reservedPrefix');
  @override
  late final GeneratedColumn<String> reservedPrefix = GeneratedColumn<String>(
      'reserved_prefix', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _reservedNextSeqMeta =
      const VerificationMeta('reservedNextSeq');
  @override
  late final GeneratedColumn<int> reservedNextSeq = GeneratedColumn<int>(
      'reserved_next_seq', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _reservedEndSeqMeta =
      const VerificationMeta('reservedEndSeq');
  @override
  late final GeneratedColumn<int> reservedEndSeq = GeneratedColumn<int>(
      'reserved_end_seq', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _localRevisionMeta =
      const VerificationMeta('localRevision');
  @override
  late final GeneratedColumn<int> localRevision = GeneratedColumn<int>(
      'local_revision', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('SYNCED'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        ownerId,
        name,
        category,
        isGstEnabled,
        gstin,
        stateCode,
        invoicePrefix,
        registrationType,
        addressLine1,
        city,
        stateName,
        bankName,
        bankAccountNumber,
        bankIfsc,
        upiId,
        role,
        permissionsJson,
        reservedPrefix,
        reservedNextSeq,
        reservedEndSeq,
        version,
        localRevision,
        syncStatus,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_businesses';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalBusinessesData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(_ownerIdMeta,
          ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta));
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    }
    if (data.containsKey('is_gst_enabled')) {
      context.handle(
          _isGstEnabledMeta,
          isGstEnabled.isAcceptableOrUnknown(
              data['is_gst_enabled']!, _isGstEnabledMeta));
    }
    if (data.containsKey('gstin')) {
      context.handle(
          _gstinMeta, gstin.isAcceptableOrUnknown(data['gstin']!, _gstinMeta));
    }
    if (data.containsKey('state_code')) {
      context.handle(_stateCodeMeta,
          stateCode.isAcceptableOrUnknown(data['state_code']!, _stateCodeMeta));
    }
    if (data.containsKey('invoice_prefix')) {
      context.handle(
          _invoicePrefixMeta,
          invoicePrefix.isAcceptableOrUnknown(
              data['invoice_prefix']!, _invoicePrefixMeta));
    }
    if (data.containsKey('registration_type')) {
      context.handle(
          _registrationTypeMeta,
          registrationType.isAcceptableOrUnknown(
              data['registration_type']!, _registrationTypeMeta));
    }
    if (data.containsKey('address_line1')) {
      context.handle(
          _addressLine1Meta,
          addressLine1.isAcceptableOrUnknown(
              data['address_line1']!, _addressLine1Meta));
    }
    if (data.containsKey('city')) {
      context.handle(
          _cityMeta, city.isAcceptableOrUnknown(data['city']!, _cityMeta));
    }
    if (data.containsKey('state_name')) {
      context.handle(_stateNameMeta,
          stateName.isAcceptableOrUnknown(data['state_name']!, _stateNameMeta));
    }
    if (data.containsKey('bank_name')) {
      context.handle(_bankNameMeta,
          bankName.isAcceptableOrUnknown(data['bank_name']!, _bankNameMeta));
    }
    if (data.containsKey('bank_account_number')) {
      context.handle(
          _bankAccountNumberMeta,
          bankAccountNumber.isAcceptableOrUnknown(
              data['bank_account_number']!, _bankAccountNumberMeta));
    }
    if (data.containsKey('bank_ifsc')) {
      context.handle(_bankIfscMeta,
          bankIfsc.isAcceptableOrUnknown(data['bank_ifsc']!, _bankIfscMeta));
    }
    if (data.containsKey('upi_id')) {
      context.handle(
          _upiIdMeta, upiId.isAcceptableOrUnknown(data['upi_id']!, _upiIdMeta));
    }
    if (data.containsKey('role')) {
      context.handle(
          _roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    }
    if (data.containsKey('permissions_json')) {
      context.handle(
          _permissionsJsonMeta,
          permissionsJson.isAcceptableOrUnknown(
              data['permissions_json']!, _permissionsJsonMeta));
    }
    if (data.containsKey('reserved_prefix')) {
      context.handle(
          _reservedPrefixMeta,
          reservedPrefix.isAcceptableOrUnknown(
              data['reserved_prefix']!, _reservedPrefixMeta));
    }
    if (data.containsKey('reserved_next_seq')) {
      context.handle(
          _reservedNextSeqMeta,
          reservedNextSeq.isAcceptableOrUnknown(
              data['reserved_next_seq']!, _reservedNextSeqMeta));
    }
    if (data.containsKey('reserved_end_seq')) {
      context.handle(
          _reservedEndSeqMeta,
          reservedEndSeq.isAcceptableOrUnknown(
              data['reserved_end_seq']!, _reservedEndSeqMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('local_revision')) {
      context.handle(
          _localRevisionMeta,
          localRevision.isAcceptableOrUnknown(
              data['local_revision']!, _localRevisionMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalBusinessesData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalBusinessesData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      ownerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}owner_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      isGstEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_gst_enabled'])!,
      gstin: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}gstin']),
      stateCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}state_code']),
      invoicePrefix: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}invoice_prefix'])!,
      registrationType: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}registration_type'])!,
      addressLine1: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}address_line1']),
      city: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}city']),
      stateName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}state_name']),
      bankName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bank_name']),
      bankAccountNumber: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}bank_account_number']),
      bankIfsc: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bank_ifsc']),
      upiId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}upi_id']),
      role: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      permissionsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}permissions_json'])!,
      reservedPrefix: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reserved_prefix']),
      reservedNextSeq: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reserved_next_seq'])!,
      reservedEndSeq: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reserved_end_seq'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      localRevision: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}local_revision'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $LocalBusinessesTable createAlias(String alias) {
    return $LocalBusinessesTable(attachedDatabase, alias);
  }
}

class LocalBusinessesData extends DataClass
    implements Insertable<LocalBusinessesData> {
  final String id;
  final String ownerId;
  final String name;
  final String category;
  final bool isGstEnabled;
  final String? gstin;
  final String? stateCode;
  final String invoicePrefix;
  final String registrationType;
  final String? addressLine1;
  final String? city;
  final String? stateName;
  final String? bankName;
  final String? bankAccountNumber;
  final String? bankIfsc;
  final String? upiId;
  final String role;
  final String permissionsJson;
  final String? reservedPrefix;
  final int reservedNextSeq;
  final int reservedEndSeq;
  final int version;
  final int localRevision;
  final String syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const LocalBusinessesData(
      {required this.id,
      required this.ownerId,
      required this.name,
      required this.category,
      required this.isGstEnabled,
      this.gstin,
      this.stateCode,
      required this.invoicePrefix,
      required this.registrationType,
      this.addressLine1,
      this.city,
      this.stateName,
      this.bankName,
      this.bankAccountNumber,
      this.bankIfsc,
      this.upiId,
      required this.role,
      required this.permissionsJson,
      this.reservedPrefix,
      required this.reservedNextSeq,
      required this.reservedEndSeq,
      required this.version,
      required this.localRevision,
      required this.syncStatus,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    map['is_gst_enabled'] = Variable<bool>(isGstEnabled);
    if (!nullToAbsent || gstin != null) {
      map['gstin'] = Variable<String>(gstin);
    }
    if (!nullToAbsent || stateCode != null) {
      map['state_code'] = Variable<String>(stateCode);
    }
    map['invoice_prefix'] = Variable<String>(invoicePrefix);
    map['registration_type'] = Variable<String>(registrationType);
    if (!nullToAbsent || addressLine1 != null) {
      map['address_line1'] = Variable<String>(addressLine1);
    }
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    if (!nullToAbsent || stateName != null) {
      map['state_name'] = Variable<String>(stateName);
    }
    if (!nullToAbsent || bankName != null) {
      map['bank_name'] = Variable<String>(bankName);
    }
    if (!nullToAbsent || bankAccountNumber != null) {
      map['bank_account_number'] = Variable<String>(bankAccountNumber);
    }
    if (!nullToAbsent || bankIfsc != null) {
      map['bank_ifsc'] = Variable<String>(bankIfsc);
    }
    if (!nullToAbsent || upiId != null) {
      map['upi_id'] = Variable<String>(upiId);
    }
    map['role'] = Variable<String>(role);
    map['permissions_json'] = Variable<String>(permissionsJson);
    if (!nullToAbsent || reservedPrefix != null) {
      map['reserved_prefix'] = Variable<String>(reservedPrefix);
    }
    map['reserved_next_seq'] = Variable<int>(reservedNextSeq);
    map['reserved_end_seq'] = Variable<int>(reservedEndSeq);
    map['version'] = Variable<int>(version);
    map['local_revision'] = Variable<int>(localRevision);
    map['sync_status'] = Variable<String>(syncStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  LocalBusinessesCompanion toCompanion(bool nullToAbsent) {
    return LocalBusinessesCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      name: Value(name),
      category: Value(category),
      isGstEnabled: Value(isGstEnabled),
      gstin:
          gstin == null && nullToAbsent ? const Value.absent() : Value(gstin),
      stateCode: stateCode == null && nullToAbsent
          ? const Value.absent()
          : Value(stateCode),
      invoicePrefix: Value(invoicePrefix),
      registrationType: Value(registrationType),
      addressLine1: addressLine1 == null && nullToAbsent
          ? const Value.absent()
          : Value(addressLine1),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
      stateName: stateName == null && nullToAbsent
          ? const Value.absent()
          : Value(stateName),
      bankName: bankName == null && nullToAbsent
          ? const Value.absent()
          : Value(bankName),
      bankAccountNumber: bankAccountNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(bankAccountNumber),
      bankIfsc: bankIfsc == null && nullToAbsent
          ? const Value.absent()
          : Value(bankIfsc),
      upiId:
          upiId == null && nullToAbsent ? const Value.absent() : Value(upiId),
      role: Value(role),
      permissionsJson: Value(permissionsJson),
      reservedPrefix: reservedPrefix == null && nullToAbsent
          ? const Value.absent()
          : Value(reservedPrefix),
      reservedNextSeq: Value(reservedNextSeq),
      reservedEndSeq: Value(reservedEndSeq),
      version: Value(version),
      localRevision: Value(localRevision),
      syncStatus: Value(syncStatus),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalBusinessesData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalBusinessesData(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      isGstEnabled: serializer.fromJson<bool>(json['isGstEnabled']),
      gstin: serializer.fromJson<String?>(json['gstin']),
      stateCode: serializer.fromJson<String?>(json['stateCode']),
      invoicePrefix: serializer.fromJson<String>(json['invoicePrefix']),
      registrationType: serializer.fromJson<String>(json['registrationType']),
      addressLine1: serializer.fromJson<String?>(json['addressLine1']),
      city: serializer.fromJson<String?>(json['city']),
      stateName: serializer.fromJson<String?>(json['stateName']),
      bankName: serializer.fromJson<String?>(json['bankName']),
      bankAccountNumber:
          serializer.fromJson<String?>(json['bankAccountNumber']),
      bankIfsc: serializer.fromJson<String?>(json['bankIfsc']),
      upiId: serializer.fromJson<String?>(json['upiId']),
      role: serializer.fromJson<String>(json['role']),
      permissionsJson: serializer.fromJson<String>(json['permissionsJson']),
      reservedPrefix: serializer.fromJson<String?>(json['reservedPrefix']),
      reservedNextSeq: serializer.fromJson<int>(json['reservedNextSeq']),
      reservedEndSeq: serializer.fromJson<int>(json['reservedEndSeq']),
      version: serializer.fromJson<int>(json['version']),
      localRevision: serializer.fromJson<int>(json['localRevision']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String>(ownerId),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'isGstEnabled': serializer.toJson<bool>(isGstEnabled),
      'gstin': serializer.toJson<String?>(gstin),
      'stateCode': serializer.toJson<String?>(stateCode),
      'invoicePrefix': serializer.toJson<String>(invoicePrefix),
      'registrationType': serializer.toJson<String>(registrationType),
      'addressLine1': serializer.toJson<String?>(addressLine1),
      'city': serializer.toJson<String?>(city),
      'stateName': serializer.toJson<String?>(stateName),
      'bankName': serializer.toJson<String?>(bankName),
      'bankAccountNumber': serializer.toJson<String?>(bankAccountNumber),
      'bankIfsc': serializer.toJson<String?>(bankIfsc),
      'upiId': serializer.toJson<String?>(upiId),
      'role': serializer.toJson<String>(role),
      'permissionsJson': serializer.toJson<String>(permissionsJson),
      'reservedPrefix': serializer.toJson<String?>(reservedPrefix),
      'reservedNextSeq': serializer.toJson<int>(reservedNextSeq),
      'reservedEndSeq': serializer.toJson<int>(reservedEndSeq),
      'version': serializer.toJson<int>(version),
      'localRevision': serializer.toJson<int>(localRevision),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalBusinessesData copyWith(
          {String? id,
          String? ownerId,
          String? name,
          String? category,
          bool? isGstEnabled,
          Value<String?> gstin = const Value.absent(),
          Value<String?> stateCode = const Value.absent(),
          String? invoicePrefix,
          String? registrationType,
          Value<String?> addressLine1 = const Value.absent(),
          Value<String?> city = const Value.absent(),
          Value<String?> stateName = const Value.absent(),
          Value<String?> bankName = const Value.absent(),
          Value<String?> bankAccountNumber = const Value.absent(),
          Value<String?> bankIfsc = const Value.absent(),
          Value<String?> upiId = const Value.absent(),
          String? role,
          String? permissionsJson,
          Value<String?> reservedPrefix = const Value.absent(),
          int? reservedNextSeq,
          int? reservedEndSeq,
          int? version,
          int? localRevision,
          String? syncStatus,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      LocalBusinessesData(
        id: id ?? this.id,
        ownerId: ownerId ?? this.ownerId,
        name: name ?? this.name,
        category: category ?? this.category,
        isGstEnabled: isGstEnabled ?? this.isGstEnabled,
        gstin: gstin.present ? gstin.value : this.gstin,
        stateCode: stateCode.present ? stateCode.value : this.stateCode,
        invoicePrefix: invoicePrefix ?? this.invoicePrefix,
        registrationType: registrationType ?? this.registrationType,
        addressLine1:
            addressLine1.present ? addressLine1.value : this.addressLine1,
        city: city.present ? city.value : this.city,
        stateName: stateName.present ? stateName.value : this.stateName,
        bankName: bankName.present ? bankName.value : this.bankName,
        bankAccountNumber: bankAccountNumber.present
            ? bankAccountNumber.value
            : this.bankAccountNumber,
        bankIfsc: bankIfsc.present ? bankIfsc.value : this.bankIfsc,
        upiId: upiId.present ? upiId.value : this.upiId,
        role: role ?? this.role,
        permissionsJson: permissionsJson ?? this.permissionsJson,
        reservedPrefix:
            reservedPrefix.present ? reservedPrefix.value : this.reservedPrefix,
        reservedNextSeq: reservedNextSeq ?? this.reservedNextSeq,
        reservedEndSeq: reservedEndSeq ?? this.reservedEndSeq,
        version: version ?? this.version,
        localRevision: localRevision ?? this.localRevision,
        syncStatus: syncStatus ?? this.syncStatus,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  LocalBusinessesData copyWithCompanion(LocalBusinessesCompanion data) {
    return LocalBusinessesData(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      isGstEnabled: data.isGstEnabled.present
          ? data.isGstEnabled.value
          : this.isGstEnabled,
      gstin: data.gstin.present ? data.gstin.value : this.gstin,
      stateCode: data.stateCode.present ? data.stateCode.value : this.stateCode,
      invoicePrefix: data.invoicePrefix.present
          ? data.invoicePrefix.value
          : this.invoicePrefix,
      registrationType: data.registrationType.present
          ? data.registrationType.value
          : this.registrationType,
      addressLine1: data.addressLine1.present
          ? data.addressLine1.value
          : this.addressLine1,
      city: data.city.present ? data.city.value : this.city,
      stateName: data.stateName.present ? data.stateName.value : this.stateName,
      bankName: data.bankName.present ? data.bankName.value : this.bankName,
      bankAccountNumber: data.bankAccountNumber.present
          ? data.bankAccountNumber.value
          : this.bankAccountNumber,
      bankIfsc: data.bankIfsc.present ? data.bankIfsc.value : this.bankIfsc,
      upiId: data.upiId.present ? data.upiId.value : this.upiId,
      role: data.role.present ? data.role.value : this.role,
      permissionsJson: data.permissionsJson.present
          ? data.permissionsJson.value
          : this.permissionsJson,
      reservedPrefix: data.reservedPrefix.present
          ? data.reservedPrefix.value
          : this.reservedPrefix,
      reservedNextSeq: data.reservedNextSeq.present
          ? data.reservedNextSeq.value
          : this.reservedNextSeq,
      reservedEndSeq: data.reservedEndSeq.present
          ? data.reservedEndSeq.value
          : this.reservedEndSeq,
      version: data.version.present ? data.version.value : this.version,
      localRevision: data.localRevision.present
          ? data.localRevision.value
          : this.localRevision,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalBusinessesData(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('isGstEnabled: $isGstEnabled, ')
          ..write('gstin: $gstin, ')
          ..write('stateCode: $stateCode, ')
          ..write('invoicePrefix: $invoicePrefix, ')
          ..write('registrationType: $registrationType, ')
          ..write('addressLine1: $addressLine1, ')
          ..write('city: $city, ')
          ..write('stateName: $stateName, ')
          ..write('bankName: $bankName, ')
          ..write('bankAccountNumber: $bankAccountNumber, ')
          ..write('bankIfsc: $bankIfsc, ')
          ..write('upiId: $upiId, ')
          ..write('role: $role, ')
          ..write('permissionsJson: $permissionsJson, ')
          ..write('reservedPrefix: $reservedPrefix, ')
          ..write('reservedNextSeq: $reservedNextSeq, ')
          ..write('reservedEndSeq: $reservedEndSeq, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        ownerId,
        name,
        category,
        isGstEnabled,
        gstin,
        stateCode,
        invoicePrefix,
        registrationType,
        addressLine1,
        city,
        stateName,
        bankName,
        bankAccountNumber,
        bankIfsc,
        upiId,
        role,
        permissionsJson,
        reservedPrefix,
        reservedNextSeq,
        reservedEndSeq,
        version,
        localRevision,
        syncStatus,
        createdAt,
        updatedAt,
        deletedAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalBusinessesData &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.name == this.name &&
          other.category == this.category &&
          other.isGstEnabled == this.isGstEnabled &&
          other.gstin == this.gstin &&
          other.stateCode == this.stateCode &&
          other.invoicePrefix == this.invoicePrefix &&
          other.registrationType == this.registrationType &&
          other.addressLine1 == this.addressLine1 &&
          other.city == this.city &&
          other.stateName == this.stateName &&
          other.bankName == this.bankName &&
          other.bankAccountNumber == this.bankAccountNumber &&
          other.bankIfsc == this.bankIfsc &&
          other.upiId == this.upiId &&
          other.role == this.role &&
          other.permissionsJson == this.permissionsJson &&
          other.reservedPrefix == this.reservedPrefix &&
          other.reservedNextSeq == this.reservedNextSeq &&
          other.reservedEndSeq == this.reservedEndSeq &&
          other.version == this.version &&
          other.localRevision == this.localRevision &&
          other.syncStatus == this.syncStatus &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class LocalBusinessesCompanion extends UpdateCompanion<LocalBusinessesData> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> name;
  final Value<String> category;
  final Value<bool> isGstEnabled;
  final Value<String?> gstin;
  final Value<String?> stateCode;
  final Value<String> invoicePrefix;
  final Value<String> registrationType;
  final Value<String?> addressLine1;
  final Value<String?> city;
  final Value<String?> stateName;
  final Value<String?> bankName;
  final Value<String?> bankAccountNumber;
  final Value<String?> bankIfsc;
  final Value<String?> upiId;
  final Value<String> role;
  final Value<String> permissionsJson;
  final Value<String?> reservedPrefix;
  final Value<int> reservedNextSeq;
  final Value<int> reservedEndSeq;
  final Value<int> version;
  final Value<int> localRevision;
  final Value<String> syncStatus;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const LocalBusinessesCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.isGstEnabled = const Value.absent(),
    this.gstin = const Value.absent(),
    this.stateCode = const Value.absent(),
    this.invoicePrefix = const Value.absent(),
    this.registrationType = const Value.absent(),
    this.addressLine1 = const Value.absent(),
    this.city = const Value.absent(),
    this.stateName = const Value.absent(),
    this.bankName = const Value.absent(),
    this.bankAccountNumber = const Value.absent(),
    this.bankIfsc = const Value.absent(),
    this.upiId = const Value.absent(),
    this.role = const Value.absent(),
    this.permissionsJson = const Value.absent(),
    this.reservedPrefix = const Value.absent(),
    this.reservedNextSeq = const Value.absent(),
    this.reservedEndSeq = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalBusinessesCompanion.insert({
    required String id,
    required String ownerId,
    required String name,
    this.category = const Value.absent(),
    this.isGstEnabled = const Value.absent(),
    this.gstin = const Value.absent(),
    this.stateCode = const Value.absent(),
    this.invoicePrefix = const Value.absent(),
    this.registrationType = const Value.absent(),
    this.addressLine1 = const Value.absent(),
    this.city = const Value.absent(),
    this.stateName = const Value.absent(),
    this.bankName = const Value.absent(),
    this.bankAccountNumber = const Value.absent(),
    this.bankIfsc = const Value.absent(),
    this.upiId = const Value.absent(),
    this.role = const Value.absent(),
    this.permissionsJson = const Value.absent(),
    this.reservedPrefix = const Value.absent(),
    this.reservedNextSeq = const Value.absent(),
    this.reservedEndSeq = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        ownerId = Value(ownerId),
        name = Value(name);
  static Insertable<LocalBusinessesData> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? name,
    Expression<String>? category,
    Expression<bool>? isGstEnabled,
    Expression<String>? gstin,
    Expression<String>? stateCode,
    Expression<String>? invoicePrefix,
    Expression<String>? registrationType,
    Expression<String>? addressLine1,
    Expression<String>? city,
    Expression<String>? stateName,
    Expression<String>? bankName,
    Expression<String>? bankAccountNumber,
    Expression<String>? bankIfsc,
    Expression<String>? upiId,
    Expression<String>? role,
    Expression<String>? permissionsJson,
    Expression<String>? reservedPrefix,
    Expression<int>? reservedNextSeq,
    Expression<int>? reservedEndSeq,
    Expression<int>? version,
    Expression<int>? localRevision,
    Expression<String>? syncStatus,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (isGstEnabled != null) 'is_gst_enabled': isGstEnabled,
      if (gstin != null) 'gstin': gstin,
      if (stateCode != null) 'state_code': stateCode,
      if (invoicePrefix != null) 'invoice_prefix': invoicePrefix,
      if (registrationType != null) 'registration_type': registrationType,
      if (addressLine1 != null) 'address_line1': addressLine1,
      if (city != null) 'city': city,
      if (stateName != null) 'state_name': stateName,
      if (bankName != null) 'bank_name': bankName,
      if (bankAccountNumber != null) 'bank_account_number': bankAccountNumber,
      if (bankIfsc != null) 'bank_ifsc': bankIfsc,
      if (upiId != null) 'upi_id': upiId,
      if (role != null) 'role': role,
      if (permissionsJson != null) 'permissions_json': permissionsJson,
      if (reservedPrefix != null) 'reserved_prefix': reservedPrefix,
      if (reservedNextSeq != null) 'reserved_next_seq': reservedNextSeq,
      if (reservedEndSeq != null) 'reserved_end_seq': reservedEndSeq,
      if (version != null) 'version': version,
      if (localRevision != null) 'local_revision': localRevision,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalBusinessesCompanion copyWith(
      {Value<String>? id,
      Value<String>? ownerId,
      Value<String>? name,
      Value<String>? category,
      Value<bool>? isGstEnabled,
      Value<String?>? gstin,
      Value<String?>? stateCode,
      Value<String>? invoicePrefix,
      Value<String>? registrationType,
      Value<String?>? addressLine1,
      Value<String?>? city,
      Value<String?>? stateName,
      Value<String?>? bankName,
      Value<String?>? bankAccountNumber,
      Value<String?>? bankIfsc,
      Value<String?>? upiId,
      Value<String>? role,
      Value<String>? permissionsJson,
      Value<String?>? reservedPrefix,
      Value<int>? reservedNextSeq,
      Value<int>? reservedEndSeq,
      Value<int>? version,
      Value<int>? localRevision,
      Value<String>? syncStatus,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return LocalBusinessesCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      category: category ?? this.category,
      isGstEnabled: isGstEnabled ?? this.isGstEnabled,
      gstin: gstin ?? this.gstin,
      stateCode: stateCode ?? this.stateCode,
      invoicePrefix: invoicePrefix ?? this.invoicePrefix,
      registrationType: registrationType ?? this.registrationType,
      addressLine1: addressLine1 ?? this.addressLine1,
      city: city ?? this.city,
      stateName: stateName ?? this.stateName,
      bankName: bankName ?? this.bankName,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      bankIfsc: bankIfsc ?? this.bankIfsc,
      upiId: upiId ?? this.upiId,
      role: role ?? this.role,
      permissionsJson: permissionsJson ?? this.permissionsJson,
      reservedPrefix: reservedPrefix ?? this.reservedPrefix,
      reservedNextSeq: reservedNextSeq ?? this.reservedNextSeq,
      reservedEndSeq: reservedEndSeq ?? this.reservedEndSeq,
      version: version ?? this.version,
      localRevision: localRevision ?? this.localRevision,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (isGstEnabled.present) {
      map['is_gst_enabled'] = Variable<bool>(isGstEnabled.value);
    }
    if (gstin.present) {
      map['gstin'] = Variable<String>(gstin.value);
    }
    if (stateCode.present) {
      map['state_code'] = Variable<String>(stateCode.value);
    }
    if (invoicePrefix.present) {
      map['invoice_prefix'] = Variable<String>(invoicePrefix.value);
    }
    if (registrationType.present) {
      map['registration_type'] = Variable<String>(registrationType.value);
    }
    if (addressLine1.present) {
      map['address_line1'] = Variable<String>(addressLine1.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (stateName.present) {
      map['state_name'] = Variable<String>(stateName.value);
    }
    if (bankName.present) {
      map['bank_name'] = Variable<String>(bankName.value);
    }
    if (bankAccountNumber.present) {
      map['bank_account_number'] = Variable<String>(bankAccountNumber.value);
    }
    if (bankIfsc.present) {
      map['bank_ifsc'] = Variable<String>(bankIfsc.value);
    }
    if (upiId.present) {
      map['upi_id'] = Variable<String>(upiId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (permissionsJson.present) {
      map['permissions_json'] = Variable<String>(permissionsJson.value);
    }
    if (reservedPrefix.present) {
      map['reserved_prefix'] = Variable<String>(reservedPrefix.value);
    }
    if (reservedNextSeq.present) {
      map['reserved_next_seq'] = Variable<int>(reservedNextSeq.value);
    }
    if (reservedEndSeq.present) {
      map['reserved_end_seq'] = Variable<int>(reservedEndSeq.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (localRevision.present) {
      map['local_revision'] = Variable<int>(localRevision.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalBusinessesCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('isGstEnabled: $isGstEnabled, ')
          ..write('gstin: $gstin, ')
          ..write('stateCode: $stateCode, ')
          ..write('invoicePrefix: $invoicePrefix, ')
          ..write('registrationType: $registrationType, ')
          ..write('addressLine1: $addressLine1, ')
          ..write('city: $city, ')
          ..write('stateName: $stateName, ')
          ..write('bankName: $bankName, ')
          ..write('bankAccountNumber: $bankAccountNumber, ')
          ..write('bankIfsc: $bankIfsc, ')
          ..write('upiId: $upiId, ')
          ..write('role: $role, ')
          ..write('permissionsJson: $permissionsJson, ')
          ..write('reservedPrefix: $reservedPrefix, ')
          ..write('reservedNextSeq: $reservedNextSeq, ')
          ..write('reservedEndSeq: $reservedEndSeq, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalBusinessMembersTable extends LocalBusinessMembers
    with TableInfo<$LocalBusinessMembersTable, LocalBusinessMember> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalBusinessMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES local_businesses (id) ON DELETE CASCADE'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
      'role', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('OWNER'));
  static const VerificationMeta _permissionsJsonMeta =
      const VerificationMeta('permissionsJson');
  @override
  late final GeneratedColumn<String> permissionsJson = GeneratedColumn<String>(
      'permissions_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _localRevisionMeta =
      const VerificationMeta('localRevision');
  @override
  late final GeneratedColumn<int> localRevision = GeneratedColumn<int>(
      'local_revision', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('SYNCED'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        userId,
        role,
        permissionsJson,
        isActive,
        version,
        localRevision,
        syncStatus,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_business_members';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalBusinessMember> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
          _roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    }
    if (data.containsKey('permissions_json')) {
      context.handle(
          _permissionsJsonMeta,
          permissionsJson.isAcceptableOrUnknown(
              data['permissions_json']!, _permissionsJsonMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('local_revision')) {
      context.handle(
          _localRevisionMeta,
          localRevision.isAcceptableOrUnknown(
              data['local_revision']!, _localRevisionMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalBusinessMember map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalBusinessMember(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      role: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      permissionsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}permissions_json'])!,
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      localRevision: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}local_revision'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LocalBusinessMembersTable createAlias(String alias) {
    return $LocalBusinessMembersTable(attachedDatabase, alias);
  }
}

class LocalBusinessMember extends DataClass
    implements Insertable<LocalBusinessMember> {
  final String id;
  final String businessId;
  final String userId;
  final String role;
  final String permissionsJson;
  final bool isActive;
  final int version;
  final int localRevision;
  final String syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  const LocalBusinessMember(
      {required this.id,
      required this.businessId,
      required this.userId,
      required this.role,
      required this.permissionsJson,
      required this.isActive,
      required this.version,
      required this.localRevision,
      required this.syncStatus,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['user_id'] = Variable<String>(userId);
    map['role'] = Variable<String>(role);
    map['permissions_json'] = Variable<String>(permissionsJson);
    map['is_active'] = Variable<bool>(isActive);
    map['version'] = Variable<int>(version);
    map['local_revision'] = Variable<int>(localRevision);
    map['sync_status'] = Variable<String>(syncStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalBusinessMembersCompanion toCompanion(bool nullToAbsent) {
    return LocalBusinessMembersCompanion(
      id: Value(id),
      businessId: Value(businessId),
      userId: Value(userId),
      role: Value(role),
      permissionsJson: Value(permissionsJson),
      isActive: Value(isActive),
      version: Value(version),
      localRevision: Value(localRevision),
      syncStatus: Value(syncStatus),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalBusinessMember.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalBusinessMember(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      userId: serializer.fromJson<String>(json['userId']),
      role: serializer.fromJson<String>(json['role']),
      permissionsJson: serializer.fromJson<String>(json['permissionsJson']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      version: serializer.fromJson<int>(json['version']),
      localRevision: serializer.fromJson<int>(json['localRevision']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'userId': serializer.toJson<String>(userId),
      'role': serializer.toJson<String>(role),
      'permissionsJson': serializer.toJson<String>(permissionsJson),
      'isActive': serializer.toJson<bool>(isActive),
      'version': serializer.toJson<int>(version),
      'localRevision': serializer.toJson<int>(localRevision),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LocalBusinessMember copyWith(
          {String? id,
          String? businessId,
          String? userId,
          String? role,
          String? permissionsJson,
          bool? isActive,
          int? version,
          int? localRevision,
          String? syncStatus,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      LocalBusinessMember(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        userId: userId ?? this.userId,
        role: role ?? this.role,
        permissionsJson: permissionsJson ?? this.permissionsJson,
        isActive: isActive ?? this.isActive,
        version: version ?? this.version,
        localRevision: localRevision ?? this.localRevision,
        syncStatus: syncStatus ?? this.syncStatus,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  LocalBusinessMember copyWithCompanion(LocalBusinessMembersCompanion data) {
    return LocalBusinessMember(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      userId: data.userId.present ? data.userId.value : this.userId,
      role: data.role.present ? data.role.value : this.role,
      permissionsJson: data.permissionsJson.present
          ? data.permissionsJson.value
          : this.permissionsJson,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      version: data.version.present ? data.version.value : this.version,
      localRevision: data.localRevision.present
          ? data.localRevision.value
          : this.localRevision,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalBusinessMember(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('permissionsJson: $permissionsJson, ')
          ..write('isActive: $isActive, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, businessId, userId, role, permissionsJson,
      isActive, version, localRevision, syncStatus, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalBusinessMember &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.userId == this.userId &&
          other.role == this.role &&
          other.permissionsJson == this.permissionsJson &&
          other.isActive == this.isActive &&
          other.version == this.version &&
          other.localRevision == this.localRevision &&
          other.syncStatus == this.syncStatus &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LocalBusinessMembersCompanion
    extends UpdateCompanion<LocalBusinessMember> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> userId;
  final Value<String> role;
  final Value<String> permissionsJson;
  final Value<bool> isActive;
  final Value<int> version;
  final Value<int> localRevision;
  final Value<String> syncStatus;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LocalBusinessMembersCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.userId = const Value.absent(),
    this.role = const Value.absent(),
    this.permissionsJson = const Value.absent(),
    this.isActive = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalBusinessMembersCompanion.insert({
    required String id,
    required String businessId,
    required String userId,
    this.role = const Value.absent(),
    this.permissionsJson = const Value.absent(),
    this.isActive = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        userId = Value(userId);
  static Insertable<LocalBusinessMember> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? userId,
    Expression<String>? role,
    Expression<String>? permissionsJson,
    Expression<bool>? isActive,
    Expression<int>? version,
    Expression<int>? localRevision,
    Expression<String>? syncStatus,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (userId != null) 'user_id': userId,
      if (role != null) 'role': role,
      if (permissionsJson != null) 'permissions_json': permissionsJson,
      if (isActive != null) 'is_active': isActive,
      if (version != null) 'version': version,
      if (localRevision != null) 'local_revision': localRevision,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalBusinessMembersCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? userId,
      Value<String>? role,
      Value<String>? permissionsJson,
      Value<bool>? isActive,
      Value<int>? version,
      Value<int>? localRevision,
      Value<String>? syncStatus,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return LocalBusinessMembersCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      permissionsJson: permissionsJson ?? this.permissionsJson,
      isActive: isActive ?? this.isActive,
      version: version ?? this.version,
      localRevision: localRevision ?? this.localRevision,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (permissionsJson.present) {
      map['permissions_json'] = Variable<String>(permissionsJson.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (localRevision.present) {
      map['local_revision'] = Variable<int>(localRevision.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalBusinessMembersCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('permissionsJson: $permissionsJson, ')
          ..write('isActive: $isActive, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalBusinessSettingsTable extends LocalBusinessSettings
    with TableInfo<$LocalBusinessSettingsTable, LocalBusinessSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalBusinessSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES local_businesses (id) ON DELETE CASCADE'));
  static const VerificationMeta _invoicePrefixMeta =
      const VerificationMeta('invoicePrefix');
  @override
  late final GeneratedColumn<String> invoicePrefix = GeneratedColumn<String>(
      'invoice_prefix', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('INV'));
  static const VerificationMeta _quotationPrefixMeta =
      const VerificationMeta('quotationPrefix');
  @override
  late final GeneratedColumn<String> quotationPrefix = GeneratedColumn<String>(
      'quotation_prefix', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('QTN'));
  static const VerificationMeta _receiptPrefixMeta =
      const VerificationMeta('receiptPrefix');
  @override
  late final GeneratedColumn<String> receiptPrefix = GeneratedColumn<String>(
      'receipt_prefix', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('RCPT'));
  static const VerificationMeta _financialYearMeta =
      const VerificationMeta('financialYear');
  @override
  late final GeneratedColumn<String> financialYear = GeneratedColumn<String>(
      'financial_year', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('2026-27'));
  static const VerificationMeta _defaultTemplateIdMeta =
      const VerificationMeta('defaultTemplateId');
  @override
  late final GeneratedColumn<String> defaultTemplateId =
      GeneratedColumn<String>('default_template_id', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _currencySymbolMeta =
      const VerificationMeta('currencySymbol');
  @override
  late final GeneratedColumn<String> currencySymbol = GeneratedColumn<String>(
      'currency_symbol', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('₹'));
  static const VerificationMeta _enableInventoryMeta =
      const VerificationMeta('enableInventory');
  @override
  late final GeneratedColumn<bool> enableInventory = GeneratedColumn<bool>(
      'enable_inventory', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("enable_inventory" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _enableRoundOffMeta =
      const VerificationMeta('enableRoundOff');
  @override
  late final GeneratedColumn<bool> enableRoundOff = GeneratedColumn<bool>(
      'enable_round_off', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("enable_round_off" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _bankNameMeta =
      const VerificationMeta('bankName');
  @override
  late final GeneratedColumn<String> bankName = GeneratedColumn<String>(
      'bank_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _bankAccountNumberMeta =
      const VerificationMeta('bankAccountNumber');
  @override
  late final GeneratedColumn<String> bankAccountNumber =
      GeneratedColumn<String>('bank_account_number', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _bankIfscMeta =
      const VerificationMeta('bankIfsc');
  @override
  late final GeneratedColumn<String> bankIfsc = GeneratedColumn<String>(
      'bank_ifsc', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _upiIdMeta = const VerificationMeta('upiId');
  @override
  late final GeneratedColumn<String> upiId = GeneratedColumn<String>(
      'upi_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _defaultTermsMeta =
      const VerificationMeta('defaultTerms');
  @override
  late final GeneratedColumn<String> defaultTerms = GeneratedColumn<String>(
      'default_terms', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _defaultNotesMeta =
      const VerificationMeta('defaultNotes');
  @override
  late final GeneratedColumn<String> defaultNotes = GeneratedColumn<String>(
      'default_notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _localRevisionMeta =
      const VerificationMeta('localRevision');
  @override
  late final GeneratedColumn<int> localRevision = GeneratedColumn<int>(
      'local_revision', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('SYNCED'));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        businessId,
        invoicePrefix,
        quotationPrefix,
        receiptPrefix,
        financialYear,
        defaultTemplateId,
        currencySymbol,
        enableInventory,
        enableRoundOff,
        bankName,
        bankAccountNumber,
        bankIfsc,
        upiId,
        defaultTerms,
        defaultNotes,
        version,
        localRevision,
        syncStatus,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_business_settings';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalBusinessSetting> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('invoice_prefix')) {
      context.handle(
          _invoicePrefixMeta,
          invoicePrefix.isAcceptableOrUnknown(
              data['invoice_prefix']!, _invoicePrefixMeta));
    }
    if (data.containsKey('quotation_prefix')) {
      context.handle(
          _quotationPrefixMeta,
          quotationPrefix.isAcceptableOrUnknown(
              data['quotation_prefix']!, _quotationPrefixMeta));
    }
    if (data.containsKey('receipt_prefix')) {
      context.handle(
          _receiptPrefixMeta,
          receiptPrefix.isAcceptableOrUnknown(
              data['receipt_prefix']!, _receiptPrefixMeta));
    }
    if (data.containsKey('financial_year')) {
      context.handle(
          _financialYearMeta,
          financialYear.isAcceptableOrUnknown(
              data['financial_year']!, _financialYearMeta));
    }
    if (data.containsKey('default_template_id')) {
      context.handle(
          _defaultTemplateIdMeta,
          defaultTemplateId.isAcceptableOrUnknown(
              data['default_template_id']!, _defaultTemplateIdMeta));
    }
    if (data.containsKey('currency_symbol')) {
      context.handle(
          _currencySymbolMeta,
          currencySymbol.isAcceptableOrUnknown(
              data['currency_symbol']!, _currencySymbolMeta));
    }
    if (data.containsKey('enable_inventory')) {
      context.handle(
          _enableInventoryMeta,
          enableInventory.isAcceptableOrUnknown(
              data['enable_inventory']!, _enableInventoryMeta));
    }
    if (data.containsKey('enable_round_off')) {
      context.handle(
          _enableRoundOffMeta,
          enableRoundOff.isAcceptableOrUnknown(
              data['enable_round_off']!, _enableRoundOffMeta));
    }
    if (data.containsKey('bank_name')) {
      context.handle(_bankNameMeta,
          bankName.isAcceptableOrUnknown(data['bank_name']!, _bankNameMeta));
    }
    if (data.containsKey('bank_account_number')) {
      context.handle(
          _bankAccountNumberMeta,
          bankAccountNumber.isAcceptableOrUnknown(
              data['bank_account_number']!, _bankAccountNumberMeta));
    }
    if (data.containsKey('bank_ifsc')) {
      context.handle(_bankIfscMeta,
          bankIfsc.isAcceptableOrUnknown(data['bank_ifsc']!, _bankIfscMeta));
    }
    if (data.containsKey('upi_id')) {
      context.handle(
          _upiIdMeta, upiId.isAcceptableOrUnknown(data['upi_id']!, _upiIdMeta));
    }
    if (data.containsKey('default_terms')) {
      context.handle(
          _defaultTermsMeta,
          defaultTerms.isAcceptableOrUnknown(
              data['default_terms']!, _defaultTermsMeta));
    }
    if (data.containsKey('default_notes')) {
      context.handle(
          _defaultNotesMeta,
          defaultNotes.isAcceptableOrUnknown(
              data['default_notes']!, _defaultNotesMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('local_revision')) {
      context.handle(
          _localRevisionMeta,
          localRevision.isAcceptableOrUnknown(
              data['local_revision']!, _localRevisionMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {businessId};
  @override
  LocalBusinessSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalBusinessSetting(
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      invoicePrefix: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}invoice_prefix'])!,
      quotationPrefix: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}quotation_prefix'])!,
      receiptPrefix: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}receipt_prefix'])!,
      financialYear: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}financial_year'])!,
      defaultTemplateId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}default_template_id']),
      currencySymbol: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}currency_symbol'])!,
      enableInventory: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}enable_inventory'])!,
      enableRoundOff: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}enable_round_off'])!,
      bankName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bank_name']),
      bankAccountNumber: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}bank_account_number']),
      bankIfsc: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bank_ifsc']),
      upiId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}upi_id']),
      defaultTerms: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}default_terms']),
      defaultNotes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}default_notes']),
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      localRevision: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}local_revision'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LocalBusinessSettingsTable createAlias(String alias) {
    return $LocalBusinessSettingsTable(attachedDatabase, alias);
  }
}

class LocalBusinessSetting extends DataClass
    implements Insertable<LocalBusinessSetting> {
  final String businessId;
  final String invoicePrefix;
  final String quotationPrefix;
  final String receiptPrefix;
  final String financialYear;
  final String? defaultTemplateId;
  final String currencySymbol;
  final bool enableInventory;
  final bool enableRoundOff;
  final String? bankName;
  final String? bankAccountNumber;
  final String? bankIfsc;
  final String? upiId;
  final String? defaultTerms;
  final String? defaultNotes;
  final int version;
  final int localRevision;
  final String syncStatus;
  final DateTime updatedAt;
  const LocalBusinessSetting(
      {required this.businessId,
      required this.invoicePrefix,
      required this.quotationPrefix,
      required this.receiptPrefix,
      required this.financialYear,
      this.defaultTemplateId,
      required this.currencySymbol,
      required this.enableInventory,
      required this.enableRoundOff,
      this.bankName,
      this.bankAccountNumber,
      this.bankIfsc,
      this.upiId,
      this.defaultTerms,
      this.defaultNotes,
      required this.version,
      required this.localRevision,
      required this.syncStatus,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['business_id'] = Variable<String>(businessId);
    map['invoice_prefix'] = Variable<String>(invoicePrefix);
    map['quotation_prefix'] = Variable<String>(quotationPrefix);
    map['receipt_prefix'] = Variable<String>(receiptPrefix);
    map['financial_year'] = Variable<String>(financialYear);
    if (!nullToAbsent || defaultTemplateId != null) {
      map['default_template_id'] = Variable<String>(defaultTemplateId);
    }
    map['currency_symbol'] = Variable<String>(currencySymbol);
    map['enable_inventory'] = Variable<bool>(enableInventory);
    map['enable_round_off'] = Variable<bool>(enableRoundOff);
    if (!nullToAbsent || bankName != null) {
      map['bank_name'] = Variable<String>(bankName);
    }
    if (!nullToAbsent || bankAccountNumber != null) {
      map['bank_account_number'] = Variable<String>(bankAccountNumber);
    }
    if (!nullToAbsent || bankIfsc != null) {
      map['bank_ifsc'] = Variable<String>(bankIfsc);
    }
    if (!nullToAbsent || upiId != null) {
      map['upi_id'] = Variable<String>(upiId);
    }
    if (!nullToAbsent || defaultTerms != null) {
      map['default_terms'] = Variable<String>(defaultTerms);
    }
    if (!nullToAbsent || defaultNotes != null) {
      map['default_notes'] = Variable<String>(defaultNotes);
    }
    map['version'] = Variable<int>(version);
    map['local_revision'] = Variable<int>(localRevision);
    map['sync_status'] = Variable<String>(syncStatus);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalBusinessSettingsCompanion toCompanion(bool nullToAbsent) {
    return LocalBusinessSettingsCompanion(
      businessId: Value(businessId),
      invoicePrefix: Value(invoicePrefix),
      quotationPrefix: Value(quotationPrefix),
      receiptPrefix: Value(receiptPrefix),
      financialYear: Value(financialYear),
      defaultTemplateId: defaultTemplateId == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultTemplateId),
      currencySymbol: Value(currencySymbol),
      enableInventory: Value(enableInventory),
      enableRoundOff: Value(enableRoundOff),
      bankName: bankName == null && nullToAbsent
          ? const Value.absent()
          : Value(bankName),
      bankAccountNumber: bankAccountNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(bankAccountNumber),
      bankIfsc: bankIfsc == null && nullToAbsent
          ? const Value.absent()
          : Value(bankIfsc),
      upiId:
          upiId == null && nullToAbsent ? const Value.absent() : Value(upiId),
      defaultTerms: defaultTerms == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultTerms),
      defaultNotes: defaultNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultNotes),
      version: Value(version),
      localRevision: Value(localRevision),
      syncStatus: Value(syncStatus),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalBusinessSetting.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalBusinessSetting(
      businessId: serializer.fromJson<String>(json['businessId']),
      invoicePrefix: serializer.fromJson<String>(json['invoicePrefix']),
      quotationPrefix: serializer.fromJson<String>(json['quotationPrefix']),
      receiptPrefix: serializer.fromJson<String>(json['receiptPrefix']),
      financialYear: serializer.fromJson<String>(json['financialYear']),
      defaultTemplateId:
          serializer.fromJson<String?>(json['defaultTemplateId']),
      currencySymbol: serializer.fromJson<String>(json['currencySymbol']),
      enableInventory: serializer.fromJson<bool>(json['enableInventory']),
      enableRoundOff: serializer.fromJson<bool>(json['enableRoundOff']),
      bankName: serializer.fromJson<String?>(json['bankName']),
      bankAccountNumber:
          serializer.fromJson<String?>(json['bankAccountNumber']),
      bankIfsc: serializer.fromJson<String?>(json['bankIfsc']),
      upiId: serializer.fromJson<String?>(json['upiId']),
      defaultTerms: serializer.fromJson<String?>(json['defaultTerms']),
      defaultNotes: serializer.fromJson<String?>(json['defaultNotes']),
      version: serializer.fromJson<int>(json['version']),
      localRevision: serializer.fromJson<int>(json['localRevision']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'businessId': serializer.toJson<String>(businessId),
      'invoicePrefix': serializer.toJson<String>(invoicePrefix),
      'quotationPrefix': serializer.toJson<String>(quotationPrefix),
      'receiptPrefix': serializer.toJson<String>(receiptPrefix),
      'financialYear': serializer.toJson<String>(financialYear),
      'defaultTemplateId': serializer.toJson<String?>(defaultTemplateId),
      'currencySymbol': serializer.toJson<String>(currencySymbol),
      'enableInventory': serializer.toJson<bool>(enableInventory),
      'enableRoundOff': serializer.toJson<bool>(enableRoundOff),
      'bankName': serializer.toJson<String?>(bankName),
      'bankAccountNumber': serializer.toJson<String?>(bankAccountNumber),
      'bankIfsc': serializer.toJson<String?>(bankIfsc),
      'upiId': serializer.toJson<String?>(upiId),
      'defaultTerms': serializer.toJson<String?>(defaultTerms),
      'defaultNotes': serializer.toJson<String?>(defaultNotes),
      'version': serializer.toJson<int>(version),
      'localRevision': serializer.toJson<int>(localRevision),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LocalBusinessSetting copyWith(
          {String? businessId,
          String? invoicePrefix,
          String? quotationPrefix,
          String? receiptPrefix,
          String? financialYear,
          Value<String?> defaultTemplateId = const Value.absent(),
          String? currencySymbol,
          bool? enableInventory,
          bool? enableRoundOff,
          Value<String?> bankName = const Value.absent(),
          Value<String?> bankAccountNumber = const Value.absent(),
          Value<String?> bankIfsc = const Value.absent(),
          Value<String?> upiId = const Value.absent(),
          Value<String?> defaultTerms = const Value.absent(),
          Value<String?> defaultNotes = const Value.absent(),
          int? version,
          int? localRevision,
          String? syncStatus,
          DateTime? updatedAt}) =>
      LocalBusinessSetting(
        businessId: businessId ?? this.businessId,
        invoicePrefix: invoicePrefix ?? this.invoicePrefix,
        quotationPrefix: quotationPrefix ?? this.quotationPrefix,
        receiptPrefix: receiptPrefix ?? this.receiptPrefix,
        financialYear: financialYear ?? this.financialYear,
        defaultTemplateId: defaultTemplateId.present
            ? defaultTemplateId.value
            : this.defaultTemplateId,
        currencySymbol: currencySymbol ?? this.currencySymbol,
        enableInventory: enableInventory ?? this.enableInventory,
        enableRoundOff: enableRoundOff ?? this.enableRoundOff,
        bankName: bankName.present ? bankName.value : this.bankName,
        bankAccountNumber: bankAccountNumber.present
            ? bankAccountNumber.value
            : this.bankAccountNumber,
        bankIfsc: bankIfsc.present ? bankIfsc.value : this.bankIfsc,
        upiId: upiId.present ? upiId.value : this.upiId,
        defaultTerms:
            defaultTerms.present ? defaultTerms.value : this.defaultTerms,
        defaultNotes:
            defaultNotes.present ? defaultNotes.value : this.defaultNotes,
        version: version ?? this.version,
        localRevision: localRevision ?? this.localRevision,
        syncStatus: syncStatus ?? this.syncStatus,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  LocalBusinessSetting copyWithCompanion(LocalBusinessSettingsCompanion data) {
    return LocalBusinessSetting(
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      invoicePrefix: data.invoicePrefix.present
          ? data.invoicePrefix.value
          : this.invoicePrefix,
      quotationPrefix: data.quotationPrefix.present
          ? data.quotationPrefix.value
          : this.quotationPrefix,
      receiptPrefix: data.receiptPrefix.present
          ? data.receiptPrefix.value
          : this.receiptPrefix,
      financialYear: data.financialYear.present
          ? data.financialYear.value
          : this.financialYear,
      defaultTemplateId: data.defaultTemplateId.present
          ? data.defaultTemplateId.value
          : this.defaultTemplateId,
      currencySymbol: data.currencySymbol.present
          ? data.currencySymbol.value
          : this.currencySymbol,
      enableInventory: data.enableInventory.present
          ? data.enableInventory.value
          : this.enableInventory,
      enableRoundOff: data.enableRoundOff.present
          ? data.enableRoundOff.value
          : this.enableRoundOff,
      bankName: data.bankName.present ? data.bankName.value : this.bankName,
      bankAccountNumber: data.bankAccountNumber.present
          ? data.bankAccountNumber.value
          : this.bankAccountNumber,
      bankIfsc: data.bankIfsc.present ? data.bankIfsc.value : this.bankIfsc,
      upiId: data.upiId.present ? data.upiId.value : this.upiId,
      defaultTerms: data.defaultTerms.present
          ? data.defaultTerms.value
          : this.defaultTerms,
      defaultNotes: data.defaultNotes.present
          ? data.defaultNotes.value
          : this.defaultNotes,
      version: data.version.present ? data.version.value : this.version,
      localRevision: data.localRevision.present
          ? data.localRevision.value
          : this.localRevision,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalBusinessSetting(')
          ..write('businessId: $businessId, ')
          ..write('invoicePrefix: $invoicePrefix, ')
          ..write('quotationPrefix: $quotationPrefix, ')
          ..write('receiptPrefix: $receiptPrefix, ')
          ..write('financialYear: $financialYear, ')
          ..write('defaultTemplateId: $defaultTemplateId, ')
          ..write('currencySymbol: $currencySymbol, ')
          ..write('enableInventory: $enableInventory, ')
          ..write('enableRoundOff: $enableRoundOff, ')
          ..write('bankName: $bankName, ')
          ..write('bankAccountNumber: $bankAccountNumber, ')
          ..write('bankIfsc: $bankIfsc, ')
          ..write('upiId: $upiId, ')
          ..write('defaultTerms: $defaultTerms, ')
          ..write('defaultNotes: $defaultNotes, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      businessId,
      invoicePrefix,
      quotationPrefix,
      receiptPrefix,
      financialYear,
      defaultTemplateId,
      currencySymbol,
      enableInventory,
      enableRoundOff,
      bankName,
      bankAccountNumber,
      bankIfsc,
      upiId,
      defaultTerms,
      defaultNotes,
      version,
      localRevision,
      syncStatus,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalBusinessSetting &&
          other.businessId == this.businessId &&
          other.invoicePrefix == this.invoicePrefix &&
          other.quotationPrefix == this.quotationPrefix &&
          other.receiptPrefix == this.receiptPrefix &&
          other.financialYear == this.financialYear &&
          other.defaultTemplateId == this.defaultTemplateId &&
          other.currencySymbol == this.currencySymbol &&
          other.enableInventory == this.enableInventory &&
          other.enableRoundOff == this.enableRoundOff &&
          other.bankName == this.bankName &&
          other.bankAccountNumber == this.bankAccountNumber &&
          other.bankIfsc == this.bankIfsc &&
          other.upiId == this.upiId &&
          other.defaultTerms == this.defaultTerms &&
          other.defaultNotes == this.defaultNotes &&
          other.version == this.version &&
          other.localRevision == this.localRevision &&
          other.syncStatus == this.syncStatus &&
          other.updatedAt == this.updatedAt);
}

class LocalBusinessSettingsCompanion
    extends UpdateCompanion<LocalBusinessSetting> {
  final Value<String> businessId;
  final Value<String> invoicePrefix;
  final Value<String> quotationPrefix;
  final Value<String> receiptPrefix;
  final Value<String> financialYear;
  final Value<String?> defaultTemplateId;
  final Value<String> currencySymbol;
  final Value<bool> enableInventory;
  final Value<bool> enableRoundOff;
  final Value<String?> bankName;
  final Value<String?> bankAccountNumber;
  final Value<String?> bankIfsc;
  final Value<String?> upiId;
  final Value<String?> defaultTerms;
  final Value<String?> defaultNotes;
  final Value<int> version;
  final Value<int> localRevision;
  final Value<String> syncStatus;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LocalBusinessSettingsCompanion({
    this.businessId = const Value.absent(),
    this.invoicePrefix = const Value.absent(),
    this.quotationPrefix = const Value.absent(),
    this.receiptPrefix = const Value.absent(),
    this.financialYear = const Value.absent(),
    this.defaultTemplateId = const Value.absent(),
    this.currencySymbol = const Value.absent(),
    this.enableInventory = const Value.absent(),
    this.enableRoundOff = const Value.absent(),
    this.bankName = const Value.absent(),
    this.bankAccountNumber = const Value.absent(),
    this.bankIfsc = const Value.absent(),
    this.upiId = const Value.absent(),
    this.defaultTerms = const Value.absent(),
    this.defaultNotes = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalBusinessSettingsCompanion.insert({
    required String businessId,
    this.invoicePrefix = const Value.absent(),
    this.quotationPrefix = const Value.absent(),
    this.receiptPrefix = const Value.absent(),
    this.financialYear = const Value.absent(),
    this.defaultTemplateId = const Value.absent(),
    this.currencySymbol = const Value.absent(),
    this.enableInventory = const Value.absent(),
    this.enableRoundOff = const Value.absent(),
    this.bankName = const Value.absent(),
    this.bankAccountNumber = const Value.absent(),
    this.bankIfsc = const Value.absent(),
    this.upiId = const Value.absent(),
    this.defaultTerms = const Value.absent(),
    this.defaultNotes = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : businessId = Value(businessId);
  static Insertable<LocalBusinessSetting> custom({
    Expression<String>? businessId,
    Expression<String>? invoicePrefix,
    Expression<String>? quotationPrefix,
    Expression<String>? receiptPrefix,
    Expression<String>? financialYear,
    Expression<String>? defaultTemplateId,
    Expression<String>? currencySymbol,
    Expression<bool>? enableInventory,
    Expression<bool>? enableRoundOff,
    Expression<String>? bankName,
    Expression<String>? bankAccountNumber,
    Expression<String>? bankIfsc,
    Expression<String>? upiId,
    Expression<String>? defaultTerms,
    Expression<String>? defaultNotes,
    Expression<int>? version,
    Expression<int>? localRevision,
    Expression<String>? syncStatus,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (businessId != null) 'business_id': businessId,
      if (invoicePrefix != null) 'invoice_prefix': invoicePrefix,
      if (quotationPrefix != null) 'quotation_prefix': quotationPrefix,
      if (receiptPrefix != null) 'receipt_prefix': receiptPrefix,
      if (financialYear != null) 'financial_year': financialYear,
      if (defaultTemplateId != null) 'default_template_id': defaultTemplateId,
      if (currencySymbol != null) 'currency_symbol': currencySymbol,
      if (enableInventory != null) 'enable_inventory': enableInventory,
      if (enableRoundOff != null) 'enable_round_off': enableRoundOff,
      if (bankName != null) 'bank_name': bankName,
      if (bankAccountNumber != null) 'bank_account_number': bankAccountNumber,
      if (bankIfsc != null) 'bank_ifsc': bankIfsc,
      if (upiId != null) 'upi_id': upiId,
      if (defaultTerms != null) 'default_terms': defaultTerms,
      if (defaultNotes != null) 'default_notes': defaultNotes,
      if (version != null) 'version': version,
      if (localRevision != null) 'local_revision': localRevision,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalBusinessSettingsCompanion copyWith(
      {Value<String>? businessId,
      Value<String>? invoicePrefix,
      Value<String>? quotationPrefix,
      Value<String>? receiptPrefix,
      Value<String>? financialYear,
      Value<String?>? defaultTemplateId,
      Value<String>? currencySymbol,
      Value<bool>? enableInventory,
      Value<bool>? enableRoundOff,
      Value<String?>? bankName,
      Value<String?>? bankAccountNumber,
      Value<String?>? bankIfsc,
      Value<String?>? upiId,
      Value<String?>? defaultTerms,
      Value<String?>? defaultNotes,
      Value<int>? version,
      Value<int>? localRevision,
      Value<String>? syncStatus,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return LocalBusinessSettingsCompanion(
      businessId: businessId ?? this.businessId,
      invoicePrefix: invoicePrefix ?? this.invoicePrefix,
      quotationPrefix: quotationPrefix ?? this.quotationPrefix,
      receiptPrefix: receiptPrefix ?? this.receiptPrefix,
      financialYear: financialYear ?? this.financialYear,
      defaultTemplateId: defaultTemplateId ?? this.defaultTemplateId,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      enableInventory: enableInventory ?? this.enableInventory,
      enableRoundOff: enableRoundOff ?? this.enableRoundOff,
      bankName: bankName ?? this.bankName,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      bankIfsc: bankIfsc ?? this.bankIfsc,
      upiId: upiId ?? this.upiId,
      defaultTerms: defaultTerms ?? this.defaultTerms,
      defaultNotes: defaultNotes ?? this.defaultNotes,
      version: version ?? this.version,
      localRevision: localRevision ?? this.localRevision,
      syncStatus: syncStatus ?? this.syncStatus,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (invoicePrefix.present) {
      map['invoice_prefix'] = Variable<String>(invoicePrefix.value);
    }
    if (quotationPrefix.present) {
      map['quotation_prefix'] = Variable<String>(quotationPrefix.value);
    }
    if (receiptPrefix.present) {
      map['receipt_prefix'] = Variable<String>(receiptPrefix.value);
    }
    if (financialYear.present) {
      map['financial_year'] = Variable<String>(financialYear.value);
    }
    if (defaultTemplateId.present) {
      map['default_template_id'] = Variable<String>(defaultTemplateId.value);
    }
    if (currencySymbol.present) {
      map['currency_symbol'] = Variable<String>(currencySymbol.value);
    }
    if (enableInventory.present) {
      map['enable_inventory'] = Variable<bool>(enableInventory.value);
    }
    if (enableRoundOff.present) {
      map['enable_round_off'] = Variable<bool>(enableRoundOff.value);
    }
    if (bankName.present) {
      map['bank_name'] = Variable<String>(bankName.value);
    }
    if (bankAccountNumber.present) {
      map['bank_account_number'] = Variable<String>(bankAccountNumber.value);
    }
    if (bankIfsc.present) {
      map['bank_ifsc'] = Variable<String>(bankIfsc.value);
    }
    if (upiId.present) {
      map['upi_id'] = Variable<String>(upiId.value);
    }
    if (defaultTerms.present) {
      map['default_terms'] = Variable<String>(defaultTerms.value);
    }
    if (defaultNotes.present) {
      map['default_notes'] = Variable<String>(defaultNotes.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (localRevision.present) {
      map['local_revision'] = Variable<int>(localRevision.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalBusinessSettingsCompanion(')
          ..write('businessId: $businessId, ')
          ..write('invoicePrefix: $invoicePrefix, ')
          ..write('quotationPrefix: $quotationPrefix, ')
          ..write('receiptPrefix: $receiptPrefix, ')
          ..write('financialYear: $financialYear, ')
          ..write('defaultTemplateId: $defaultTemplateId, ')
          ..write('currencySymbol: $currencySymbol, ')
          ..write('enableInventory: $enableInventory, ')
          ..write('enableRoundOff: $enableRoundOff, ')
          ..write('bankName: $bankName, ')
          ..write('bankAccountNumber: $bankAccountNumber, ')
          ..write('bankIfsc: $bankIfsc, ')
          ..write('upiId: $upiId, ')
          ..write('defaultTerms: $defaultTerms, ')
          ..write('defaultNotes: $defaultNotes, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalCustomersTable extends LocalCustomers
    with TableInfo<$LocalCustomersTable, LocalCustomer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalCustomersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _customerTypeMeta =
      const VerificationMeta('customerType');
  @override
  late final GeneratedColumn<String> customerType = GeneratedColumn<String>(
      'customer_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('INDIVIDUAL'));
  static const VerificationMeta _companyNameMeta =
      const VerificationMeta('companyName');
  @override
  late final GeneratedColumn<String> companyName = GeneratedColumn<String>(
      'company_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _gstinMeta = const VerificationMeta('gstin');
  @override
  late final GeneratedColumn<String> gstin = GeneratedColumn<String>(
      'gstin', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _panMeta = const VerificationMeta('pan');
  @override
  late final GeneratedColumn<String> pan = GeneratedColumn<String>(
      'pan', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _openingBalancePaiseMeta =
      const VerificationMeta('openingBalancePaise');
  @override
  late final GeneratedColumn<int> openingBalancePaise = GeneratedColumn<int>(
      'opening_balance_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _currentBalancePaiseMeta =
      const VerificationMeta('currentBalancePaise');
  @override
  late final GeneratedColumn<int> currentBalancePaise = GeneratedColumn<int>(
      'current_balance_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _creditLimitPaiseMeta =
      const VerificationMeta('creditLimitPaise');
  @override
  late final GeneratedColumn<int> creditLimitPaise = GeneratedColumn<int>(
      'credit_limit_paise', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _billingAddressJsonMeta =
      const VerificationMeta('billingAddressJson');
  @override
  late final GeneratedColumn<String> billingAddressJson =
      GeneratedColumn<String>('billing_address_json', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _shippingAddressJsonMeta =
      const VerificationMeta('shippingAddressJson');
  @override
  late final GeneratedColumn<String> shippingAddressJson =
      GeneratedColumn<String>('shipping_address_json', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
      'city', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _stateNameMeta =
      const VerificationMeta('stateName');
  @override
  late final GeneratedColumn<String> stateName = GeneratedColumn<String>(
      'state_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _stateCodeMeta =
      const VerificationMeta('stateCode');
  @override
  late final GeneratedColumn<String> stateCode = GeneratedColumn<String>(
      'state_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _localRevisionMeta =
      const VerificationMeta('localRevision');
  @override
  late final GeneratedColumn<int> localRevision = GeneratedColumn<int>(
      'local_revision', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('SYNCED'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        name,
        customerType,
        companyName,
        phone,
        email,
        gstin,
        pan,
        openingBalancePaise,
        currentBalancePaise,
        creditLimitPaise,
        notes,
        billingAddressJson,
        shippingAddressJson,
        city,
        stateName,
        stateCode,
        isActive,
        version,
        localRevision,
        syncStatus,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_customers';
  @override
  VerificationContext validateIntegrity(Insertable<LocalCustomer> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('customer_type')) {
      context.handle(
          _customerTypeMeta,
          customerType.isAcceptableOrUnknown(
              data['customer_type']!, _customerTypeMeta));
    }
    if (data.containsKey('company_name')) {
      context.handle(
          _companyNameMeta,
          companyName.isAcceptableOrUnknown(
              data['company_name']!, _companyNameMeta));
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('gstin')) {
      context.handle(
          _gstinMeta, gstin.isAcceptableOrUnknown(data['gstin']!, _gstinMeta));
    }
    if (data.containsKey('pan')) {
      context.handle(
          _panMeta, pan.isAcceptableOrUnknown(data['pan']!, _panMeta));
    }
    if (data.containsKey('opening_balance_paise')) {
      context.handle(
          _openingBalancePaiseMeta,
          openingBalancePaise.isAcceptableOrUnknown(
              data['opening_balance_paise']!, _openingBalancePaiseMeta));
    }
    if (data.containsKey('current_balance_paise')) {
      context.handle(
          _currentBalancePaiseMeta,
          currentBalancePaise.isAcceptableOrUnknown(
              data['current_balance_paise']!, _currentBalancePaiseMeta));
    }
    if (data.containsKey('credit_limit_paise')) {
      context.handle(
          _creditLimitPaiseMeta,
          creditLimitPaise.isAcceptableOrUnknown(
              data['credit_limit_paise']!, _creditLimitPaiseMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('billing_address_json')) {
      context.handle(
          _billingAddressJsonMeta,
          billingAddressJson.isAcceptableOrUnknown(
              data['billing_address_json']!, _billingAddressJsonMeta));
    }
    if (data.containsKey('shipping_address_json')) {
      context.handle(
          _shippingAddressJsonMeta,
          shippingAddressJson.isAcceptableOrUnknown(
              data['shipping_address_json']!, _shippingAddressJsonMeta));
    }
    if (data.containsKey('city')) {
      context.handle(
          _cityMeta, city.isAcceptableOrUnknown(data['city']!, _cityMeta));
    }
    if (data.containsKey('state_name')) {
      context.handle(_stateNameMeta,
          stateName.isAcceptableOrUnknown(data['state_name']!, _stateNameMeta));
    }
    if (data.containsKey('state_code')) {
      context.handle(_stateCodeMeta,
          stateCode.isAcceptableOrUnknown(data['state_code']!, _stateCodeMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('local_revision')) {
      context.handle(
          _localRevisionMeta,
          localRevision.isAcceptableOrUnknown(
              data['local_revision']!, _localRevisionMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalCustomer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalCustomer(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      customerType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}customer_type'])!,
      companyName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}company_name']),
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email']),
      gstin: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}gstin']),
      pan: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}pan']),
      openingBalancePaise: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}opening_balance_paise'])!,
      currentBalancePaise: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}current_balance_paise'])!,
      creditLimitPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}credit_limit_paise']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      billingAddressJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}billing_address_json']),
      shippingAddressJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}shipping_address_json']),
      city: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}city']),
      stateName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}state_name']),
      stateCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}state_code']),
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      localRevision: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}local_revision'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $LocalCustomersTable createAlias(String alias) {
    return $LocalCustomersTable(attachedDatabase, alias);
  }
}

class LocalCustomer extends DataClass implements Insertable<LocalCustomer> {
  final String id;
  final String businessId;
  final String name;
  final String customerType;
  final String? companyName;
  final String? phone;
  final String? email;
  final String? gstin;
  final String? pan;
  final int openingBalancePaise;
  final int currentBalancePaise;
  final int? creditLimitPaise;
  final String? notes;
  final String? billingAddressJson;
  final String? shippingAddressJson;
  final String? city;
  final String? stateName;
  final String? stateCode;
  final bool isActive;
  final int version;
  final int localRevision;
  final String syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const LocalCustomer(
      {required this.id,
      required this.businessId,
      required this.name,
      required this.customerType,
      this.companyName,
      this.phone,
      this.email,
      this.gstin,
      this.pan,
      required this.openingBalancePaise,
      required this.currentBalancePaise,
      this.creditLimitPaise,
      this.notes,
      this.billingAddressJson,
      this.shippingAddressJson,
      this.city,
      this.stateName,
      this.stateCode,
      required this.isActive,
      required this.version,
      required this.localRevision,
      required this.syncStatus,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['name'] = Variable<String>(name);
    map['customer_type'] = Variable<String>(customerType);
    if (!nullToAbsent || companyName != null) {
      map['company_name'] = Variable<String>(companyName);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || gstin != null) {
      map['gstin'] = Variable<String>(gstin);
    }
    if (!nullToAbsent || pan != null) {
      map['pan'] = Variable<String>(pan);
    }
    map['opening_balance_paise'] = Variable<int>(openingBalancePaise);
    map['current_balance_paise'] = Variable<int>(currentBalancePaise);
    if (!nullToAbsent || creditLimitPaise != null) {
      map['credit_limit_paise'] = Variable<int>(creditLimitPaise);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || billingAddressJson != null) {
      map['billing_address_json'] = Variable<String>(billingAddressJson);
    }
    if (!nullToAbsent || shippingAddressJson != null) {
      map['shipping_address_json'] = Variable<String>(shippingAddressJson);
    }
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    if (!nullToAbsent || stateName != null) {
      map['state_name'] = Variable<String>(stateName);
    }
    if (!nullToAbsent || stateCode != null) {
      map['state_code'] = Variable<String>(stateCode);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['version'] = Variable<int>(version);
    map['local_revision'] = Variable<int>(localRevision);
    map['sync_status'] = Variable<String>(syncStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  LocalCustomersCompanion toCompanion(bool nullToAbsent) {
    return LocalCustomersCompanion(
      id: Value(id),
      businessId: Value(businessId),
      name: Value(name),
      customerType: Value(customerType),
      companyName: companyName == null && nullToAbsent
          ? const Value.absent()
          : Value(companyName),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      email:
          email == null && nullToAbsent ? const Value.absent() : Value(email),
      gstin:
          gstin == null && nullToAbsent ? const Value.absent() : Value(gstin),
      pan: pan == null && nullToAbsent ? const Value.absent() : Value(pan),
      openingBalancePaise: Value(openingBalancePaise),
      currentBalancePaise: Value(currentBalancePaise),
      creditLimitPaise: creditLimitPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(creditLimitPaise),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      billingAddressJson: billingAddressJson == null && nullToAbsent
          ? const Value.absent()
          : Value(billingAddressJson),
      shippingAddressJson: shippingAddressJson == null && nullToAbsent
          ? const Value.absent()
          : Value(shippingAddressJson),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
      stateName: stateName == null && nullToAbsent
          ? const Value.absent()
          : Value(stateName),
      stateCode: stateCode == null && nullToAbsent
          ? const Value.absent()
          : Value(stateCode),
      isActive: Value(isActive),
      version: Value(version),
      localRevision: Value(localRevision),
      syncStatus: Value(syncStatus),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalCustomer.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalCustomer(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      name: serializer.fromJson<String>(json['name']),
      customerType: serializer.fromJson<String>(json['customerType']),
      companyName: serializer.fromJson<String?>(json['companyName']),
      phone: serializer.fromJson<String?>(json['phone']),
      email: serializer.fromJson<String?>(json['email']),
      gstin: serializer.fromJson<String?>(json['gstin']),
      pan: serializer.fromJson<String?>(json['pan']),
      openingBalancePaise:
          serializer.fromJson<int>(json['openingBalancePaise']),
      currentBalancePaise:
          serializer.fromJson<int>(json['currentBalancePaise']),
      creditLimitPaise: serializer.fromJson<int?>(json['creditLimitPaise']),
      notes: serializer.fromJson<String?>(json['notes']),
      billingAddressJson:
          serializer.fromJson<String?>(json['billingAddressJson']),
      shippingAddressJson:
          serializer.fromJson<String?>(json['shippingAddressJson']),
      city: serializer.fromJson<String?>(json['city']),
      stateName: serializer.fromJson<String?>(json['stateName']),
      stateCode: serializer.fromJson<String?>(json['stateCode']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      version: serializer.fromJson<int>(json['version']),
      localRevision: serializer.fromJson<int>(json['localRevision']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'name': serializer.toJson<String>(name),
      'customerType': serializer.toJson<String>(customerType),
      'companyName': serializer.toJson<String?>(companyName),
      'phone': serializer.toJson<String?>(phone),
      'email': serializer.toJson<String?>(email),
      'gstin': serializer.toJson<String?>(gstin),
      'pan': serializer.toJson<String?>(pan),
      'openingBalancePaise': serializer.toJson<int>(openingBalancePaise),
      'currentBalancePaise': serializer.toJson<int>(currentBalancePaise),
      'creditLimitPaise': serializer.toJson<int?>(creditLimitPaise),
      'notes': serializer.toJson<String?>(notes),
      'billingAddressJson': serializer.toJson<String?>(billingAddressJson),
      'shippingAddressJson': serializer.toJson<String?>(shippingAddressJson),
      'city': serializer.toJson<String?>(city),
      'stateName': serializer.toJson<String?>(stateName),
      'stateCode': serializer.toJson<String?>(stateCode),
      'isActive': serializer.toJson<bool>(isActive),
      'version': serializer.toJson<int>(version),
      'localRevision': serializer.toJson<int>(localRevision),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalCustomer copyWith(
          {String? id,
          String? businessId,
          String? name,
          String? customerType,
          Value<String?> companyName = const Value.absent(),
          Value<String?> phone = const Value.absent(),
          Value<String?> email = const Value.absent(),
          Value<String?> gstin = const Value.absent(),
          Value<String?> pan = const Value.absent(),
          int? openingBalancePaise,
          int? currentBalancePaise,
          Value<int?> creditLimitPaise = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          Value<String?> billingAddressJson = const Value.absent(),
          Value<String?> shippingAddressJson = const Value.absent(),
          Value<String?> city = const Value.absent(),
          Value<String?> stateName = const Value.absent(),
          Value<String?> stateCode = const Value.absent(),
          bool? isActive,
          int? version,
          int? localRevision,
          String? syncStatus,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      LocalCustomer(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        name: name ?? this.name,
        customerType: customerType ?? this.customerType,
        companyName: companyName.present ? companyName.value : this.companyName,
        phone: phone.present ? phone.value : this.phone,
        email: email.present ? email.value : this.email,
        gstin: gstin.present ? gstin.value : this.gstin,
        pan: pan.present ? pan.value : this.pan,
        openingBalancePaise: openingBalancePaise ?? this.openingBalancePaise,
        currentBalancePaise: currentBalancePaise ?? this.currentBalancePaise,
        creditLimitPaise: creditLimitPaise.present
            ? creditLimitPaise.value
            : this.creditLimitPaise,
        notes: notes.present ? notes.value : this.notes,
        billingAddressJson: billingAddressJson.present
            ? billingAddressJson.value
            : this.billingAddressJson,
        shippingAddressJson: shippingAddressJson.present
            ? shippingAddressJson.value
            : this.shippingAddressJson,
        city: city.present ? city.value : this.city,
        stateName: stateName.present ? stateName.value : this.stateName,
        stateCode: stateCode.present ? stateCode.value : this.stateCode,
        isActive: isActive ?? this.isActive,
        version: version ?? this.version,
        localRevision: localRevision ?? this.localRevision,
        syncStatus: syncStatus ?? this.syncStatus,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  LocalCustomer copyWithCompanion(LocalCustomersCompanion data) {
    return LocalCustomer(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      name: data.name.present ? data.name.value : this.name,
      customerType: data.customerType.present
          ? data.customerType.value
          : this.customerType,
      companyName:
          data.companyName.present ? data.companyName.value : this.companyName,
      phone: data.phone.present ? data.phone.value : this.phone,
      email: data.email.present ? data.email.value : this.email,
      gstin: data.gstin.present ? data.gstin.value : this.gstin,
      pan: data.pan.present ? data.pan.value : this.pan,
      openingBalancePaise: data.openingBalancePaise.present
          ? data.openingBalancePaise.value
          : this.openingBalancePaise,
      currentBalancePaise: data.currentBalancePaise.present
          ? data.currentBalancePaise.value
          : this.currentBalancePaise,
      creditLimitPaise: data.creditLimitPaise.present
          ? data.creditLimitPaise.value
          : this.creditLimitPaise,
      notes: data.notes.present ? data.notes.value : this.notes,
      billingAddressJson: data.billingAddressJson.present
          ? data.billingAddressJson.value
          : this.billingAddressJson,
      shippingAddressJson: data.shippingAddressJson.present
          ? data.shippingAddressJson.value
          : this.shippingAddressJson,
      city: data.city.present ? data.city.value : this.city,
      stateName: data.stateName.present ? data.stateName.value : this.stateName,
      stateCode: data.stateCode.present ? data.stateCode.value : this.stateCode,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      version: data.version.present ? data.version.value : this.version,
      localRevision: data.localRevision.present
          ? data.localRevision.value
          : this.localRevision,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalCustomer(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('customerType: $customerType, ')
          ..write('companyName: $companyName, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('gstin: $gstin, ')
          ..write('pan: $pan, ')
          ..write('openingBalancePaise: $openingBalancePaise, ')
          ..write('currentBalancePaise: $currentBalancePaise, ')
          ..write('creditLimitPaise: $creditLimitPaise, ')
          ..write('notes: $notes, ')
          ..write('billingAddressJson: $billingAddressJson, ')
          ..write('shippingAddressJson: $shippingAddressJson, ')
          ..write('city: $city, ')
          ..write('stateName: $stateName, ')
          ..write('stateCode: $stateCode, ')
          ..write('isActive: $isActive, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        businessId,
        name,
        customerType,
        companyName,
        phone,
        email,
        gstin,
        pan,
        openingBalancePaise,
        currentBalancePaise,
        creditLimitPaise,
        notes,
        billingAddressJson,
        shippingAddressJson,
        city,
        stateName,
        stateCode,
        isActive,
        version,
        localRevision,
        syncStatus,
        createdAt,
        updatedAt,
        deletedAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalCustomer &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.name == this.name &&
          other.customerType == this.customerType &&
          other.companyName == this.companyName &&
          other.phone == this.phone &&
          other.email == this.email &&
          other.gstin == this.gstin &&
          other.pan == this.pan &&
          other.openingBalancePaise == this.openingBalancePaise &&
          other.currentBalancePaise == this.currentBalancePaise &&
          other.creditLimitPaise == this.creditLimitPaise &&
          other.notes == this.notes &&
          other.billingAddressJson == this.billingAddressJson &&
          other.shippingAddressJson == this.shippingAddressJson &&
          other.city == this.city &&
          other.stateName == this.stateName &&
          other.stateCode == this.stateCode &&
          other.isActive == this.isActive &&
          other.version == this.version &&
          other.localRevision == this.localRevision &&
          other.syncStatus == this.syncStatus &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class LocalCustomersCompanion extends UpdateCompanion<LocalCustomer> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> name;
  final Value<String> customerType;
  final Value<String?> companyName;
  final Value<String?> phone;
  final Value<String?> email;
  final Value<String?> gstin;
  final Value<String?> pan;
  final Value<int> openingBalancePaise;
  final Value<int> currentBalancePaise;
  final Value<int?> creditLimitPaise;
  final Value<String?> notes;
  final Value<String?> billingAddressJson;
  final Value<String?> shippingAddressJson;
  final Value<String?> city;
  final Value<String?> stateName;
  final Value<String?> stateCode;
  final Value<bool> isActive;
  final Value<int> version;
  final Value<int> localRevision;
  final Value<String> syncStatus;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const LocalCustomersCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.name = const Value.absent(),
    this.customerType = const Value.absent(),
    this.companyName = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.gstin = const Value.absent(),
    this.pan = const Value.absent(),
    this.openingBalancePaise = const Value.absent(),
    this.currentBalancePaise = const Value.absent(),
    this.creditLimitPaise = const Value.absent(),
    this.notes = const Value.absent(),
    this.billingAddressJson = const Value.absent(),
    this.shippingAddressJson = const Value.absent(),
    this.city = const Value.absent(),
    this.stateName = const Value.absent(),
    this.stateCode = const Value.absent(),
    this.isActive = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalCustomersCompanion.insert({
    required String id,
    required String businessId,
    required String name,
    this.customerType = const Value.absent(),
    this.companyName = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.gstin = const Value.absent(),
    this.pan = const Value.absent(),
    this.openingBalancePaise = const Value.absent(),
    this.currentBalancePaise = const Value.absent(),
    this.creditLimitPaise = const Value.absent(),
    this.notes = const Value.absent(),
    this.billingAddressJson = const Value.absent(),
    this.shippingAddressJson = const Value.absent(),
    this.city = const Value.absent(),
    this.stateName = const Value.absent(),
    this.stateCode = const Value.absent(),
    this.isActive = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        name = Value(name);
  static Insertable<LocalCustomer> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? name,
    Expression<String>? customerType,
    Expression<String>? companyName,
    Expression<String>? phone,
    Expression<String>? email,
    Expression<String>? gstin,
    Expression<String>? pan,
    Expression<int>? openingBalancePaise,
    Expression<int>? currentBalancePaise,
    Expression<int>? creditLimitPaise,
    Expression<String>? notes,
    Expression<String>? billingAddressJson,
    Expression<String>? shippingAddressJson,
    Expression<String>? city,
    Expression<String>? stateName,
    Expression<String>? stateCode,
    Expression<bool>? isActive,
    Expression<int>? version,
    Expression<int>? localRevision,
    Expression<String>? syncStatus,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (name != null) 'name': name,
      if (customerType != null) 'customer_type': customerType,
      if (companyName != null) 'company_name': companyName,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (gstin != null) 'gstin': gstin,
      if (pan != null) 'pan': pan,
      if (openingBalancePaise != null)
        'opening_balance_paise': openingBalancePaise,
      if (currentBalancePaise != null)
        'current_balance_paise': currentBalancePaise,
      if (creditLimitPaise != null) 'credit_limit_paise': creditLimitPaise,
      if (notes != null) 'notes': notes,
      if (billingAddressJson != null)
        'billing_address_json': billingAddressJson,
      if (shippingAddressJson != null)
        'shipping_address_json': shippingAddressJson,
      if (city != null) 'city': city,
      if (stateName != null) 'state_name': stateName,
      if (stateCode != null) 'state_code': stateCode,
      if (isActive != null) 'is_active': isActive,
      if (version != null) 'version': version,
      if (localRevision != null) 'local_revision': localRevision,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalCustomersCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? name,
      Value<String>? customerType,
      Value<String?>? companyName,
      Value<String?>? phone,
      Value<String?>? email,
      Value<String?>? gstin,
      Value<String?>? pan,
      Value<int>? openingBalancePaise,
      Value<int>? currentBalancePaise,
      Value<int?>? creditLimitPaise,
      Value<String?>? notes,
      Value<String?>? billingAddressJson,
      Value<String?>? shippingAddressJson,
      Value<String?>? city,
      Value<String?>? stateName,
      Value<String?>? stateCode,
      Value<bool>? isActive,
      Value<int>? version,
      Value<int>? localRevision,
      Value<String>? syncStatus,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return LocalCustomersCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      customerType: customerType ?? this.customerType,
      companyName: companyName ?? this.companyName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      gstin: gstin ?? this.gstin,
      pan: pan ?? this.pan,
      openingBalancePaise: openingBalancePaise ?? this.openingBalancePaise,
      currentBalancePaise: currentBalancePaise ?? this.currentBalancePaise,
      creditLimitPaise: creditLimitPaise ?? this.creditLimitPaise,
      notes: notes ?? this.notes,
      billingAddressJson: billingAddressJson ?? this.billingAddressJson,
      shippingAddressJson: shippingAddressJson ?? this.shippingAddressJson,
      city: city ?? this.city,
      stateName: stateName ?? this.stateName,
      stateCode: stateCode ?? this.stateCode,
      isActive: isActive ?? this.isActive,
      version: version ?? this.version,
      localRevision: localRevision ?? this.localRevision,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (customerType.present) {
      map['customer_type'] = Variable<String>(customerType.value);
    }
    if (companyName.present) {
      map['company_name'] = Variable<String>(companyName.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (gstin.present) {
      map['gstin'] = Variable<String>(gstin.value);
    }
    if (pan.present) {
      map['pan'] = Variable<String>(pan.value);
    }
    if (openingBalancePaise.present) {
      map['opening_balance_paise'] = Variable<int>(openingBalancePaise.value);
    }
    if (currentBalancePaise.present) {
      map['current_balance_paise'] = Variable<int>(currentBalancePaise.value);
    }
    if (creditLimitPaise.present) {
      map['credit_limit_paise'] = Variable<int>(creditLimitPaise.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (billingAddressJson.present) {
      map['billing_address_json'] = Variable<String>(billingAddressJson.value);
    }
    if (shippingAddressJson.present) {
      map['shipping_address_json'] =
          Variable<String>(shippingAddressJson.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (stateName.present) {
      map['state_name'] = Variable<String>(stateName.value);
    }
    if (stateCode.present) {
      map['state_code'] = Variable<String>(stateCode.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (localRevision.present) {
      map['local_revision'] = Variable<int>(localRevision.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalCustomersCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('customerType: $customerType, ')
          ..write('companyName: $companyName, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('gstin: $gstin, ')
          ..write('pan: $pan, ')
          ..write('openingBalancePaise: $openingBalancePaise, ')
          ..write('currentBalancePaise: $currentBalancePaise, ')
          ..write('creditLimitPaise: $creditLimitPaise, ')
          ..write('notes: $notes, ')
          ..write('billingAddressJson: $billingAddressJson, ')
          ..write('shippingAddressJson: $shippingAddressJson, ')
          ..write('city: $city, ')
          ..write('stateName: $stateName, ')
          ..write('stateCode: $stateCode, ')
          ..write('isActive: $isActive, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalCustomerAddressesTable extends LocalCustomerAddresses
    with TableInfo<$LocalCustomerAddressesTable, LocalCustomerAddressesData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalCustomerAddressesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _customerIdMeta =
      const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
      'customer_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES local_customers (id) ON DELETE CASCADE'));
  static const VerificationMeta _addressTypeMeta =
      const VerificationMeta('addressType');
  @override
  late final GeneratedColumn<String> addressType = GeneratedColumn<String>(
      'address_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('BILLING'));
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
      'label', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _line1Meta = const VerificationMeta('line1');
  @override
  late final GeneratedColumn<String> line1 = GeneratedColumn<String>(
      'line1', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _line2Meta = const VerificationMeta('line2');
  @override
  late final GeneratedColumn<String> line2 = GeneratedColumn<String>(
      'line2', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
      'city', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _stateNameMeta =
      const VerificationMeta('stateName');
  @override
  late final GeneratedColumn<String> stateName = GeneratedColumn<String>(
      'state_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _stateCodeMeta =
      const VerificationMeta('stateCode');
  @override
  late final GeneratedColumn<String> stateCode = GeneratedColumn<String>(
      'state_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _pincodeMeta =
      const VerificationMeta('pincode');
  @override
  late final GeneratedColumn<String> pincode = GeneratedColumn<String>(
      'pincode', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _countryMeta =
      const VerificationMeta('country');
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
      'country', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('India'));
  static const VerificationMeta _isDefaultMeta =
      const VerificationMeta('isDefault');
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
      'is_default', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_default" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _localRevisionMeta =
      const VerificationMeta('localRevision');
  @override
  late final GeneratedColumn<int> localRevision = GeneratedColumn<int>(
      'local_revision', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('SYNCED'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        customerId,
        addressType,
        label,
        line1,
        line2,
        city,
        stateName,
        stateCode,
        pincode,
        country,
        isDefault,
        version,
        localRevision,
        syncStatus,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_customer_addresses';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalCustomerAddressesData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
          _customerIdMeta,
          customerId.isAcceptableOrUnknown(
              data['customer_id']!, _customerIdMeta));
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('address_type')) {
      context.handle(
          _addressTypeMeta,
          addressType.isAcceptableOrUnknown(
              data['address_type']!, _addressTypeMeta));
    }
    if (data.containsKey('label')) {
      context.handle(
          _labelMeta, label.isAcceptableOrUnknown(data['label']!, _labelMeta));
    }
    if (data.containsKey('line1')) {
      context.handle(
          _line1Meta, line1.isAcceptableOrUnknown(data['line1']!, _line1Meta));
    } else if (isInserting) {
      context.missing(_line1Meta);
    }
    if (data.containsKey('line2')) {
      context.handle(
          _line2Meta, line2.isAcceptableOrUnknown(data['line2']!, _line2Meta));
    }
    if (data.containsKey('city')) {
      context.handle(
          _cityMeta, city.isAcceptableOrUnknown(data['city']!, _cityMeta));
    }
    if (data.containsKey('state_name')) {
      context.handle(_stateNameMeta,
          stateName.isAcceptableOrUnknown(data['state_name']!, _stateNameMeta));
    }
    if (data.containsKey('state_code')) {
      context.handle(_stateCodeMeta,
          stateCode.isAcceptableOrUnknown(data['state_code']!, _stateCodeMeta));
    }
    if (data.containsKey('pincode')) {
      context.handle(_pincodeMeta,
          pincode.isAcceptableOrUnknown(data['pincode']!, _pincodeMeta));
    }
    if (data.containsKey('country')) {
      context.handle(_countryMeta,
          country.isAcceptableOrUnknown(data['country']!, _countryMeta));
    }
    if (data.containsKey('is_default')) {
      context.handle(_isDefaultMeta,
          isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('local_revision')) {
      context.handle(
          _localRevisionMeta,
          localRevision.isAcceptableOrUnknown(
              data['local_revision']!, _localRevisionMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalCustomerAddressesData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalCustomerAddressesData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      customerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}customer_id'])!,
      addressType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}address_type'])!,
      label: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}label']),
      line1: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}line1'])!,
      line2: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}line2']),
      city: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}city']),
      stateName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}state_name']),
      stateCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}state_code']),
      pincode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}pincode']),
      country: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}country'])!,
      isDefault: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_default'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      localRevision: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}local_revision'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $LocalCustomerAddressesTable createAlias(String alias) {
    return $LocalCustomerAddressesTable(attachedDatabase, alias);
  }
}

class LocalCustomerAddressesData extends DataClass
    implements Insertable<LocalCustomerAddressesData> {
  final String id;
  final String businessId;
  final String customerId;
  final String addressType;
  final String? label;
  final String line1;
  final String? line2;
  final String? city;
  final String? stateName;
  final String? stateCode;
  final String? pincode;
  final String country;
  final bool isDefault;
  final int version;
  final int localRevision;
  final String syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const LocalCustomerAddressesData(
      {required this.id,
      required this.businessId,
      required this.customerId,
      required this.addressType,
      this.label,
      required this.line1,
      this.line2,
      this.city,
      this.stateName,
      this.stateCode,
      this.pincode,
      required this.country,
      required this.isDefault,
      required this.version,
      required this.localRevision,
      required this.syncStatus,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['customer_id'] = Variable<String>(customerId);
    map['address_type'] = Variable<String>(addressType);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    map['line1'] = Variable<String>(line1);
    if (!nullToAbsent || line2 != null) {
      map['line2'] = Variable<String>(line2);
    }
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    if (!nullToAbsent || stateName != null) {
      map['state_name'] = Variable<String>(stateName);
    }
    if (!nullToAbsent || stateCode != null) {
      map['state_code'] = Variable<String>(stateCode);
    }
    if (!nullToAbsent || pincode != null) {
      map['pincode'] = Variable<String>(pincode);
    }
    map['country'] = Variable<String>(country);
    map['is_default'] = Variable<bool>(isDefault);
    map['version'] = Variable<int>(version);
    map['local_revision'] = Variable<int>(localRevision);
    map['sync_status'] = Variable<String>(syncStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  LocalCustomerAddressesCompanion toCompanion(bool nullToAbsent) {
    return LocalCustomerAddressesCompanion(
      id: Value(id),
      businessId: Value(businessId),
      customerId: Value(customerId),
      addressType: Value(addressType),
      label:
          label == null && nullToAbsent ? const Value.absent() : Value(label),
      line1: Value(line1),
      line2:
          line2 == null && nullToAbsent ? const Value.absent() : Value(line2),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
      stateName: stateName == null && nullToAbsent
          ? const Value.absent()
          : Value(stateName),
      stateCode: stateCode == null && nullToAbsent
          ? const Value.absent()
          : Value(stateCode),
      pincode: pincode == null && nullToAbsent
          ? const Value.absent()
          : Value(pincode),
      country: Value(country),
      isDefault: Value(isDefault),
      version: Value(version),
      localRevision: Value(localRevision),
      syncStatus: Value(syncStatus),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalCustomerAddressesData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalCustomerAddressesData(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      customerId: serializer.fromJson<String>(json['customerId']),
      addressType: serializer.fromJson<String>(json['addressType']),
      label: serializer.fromJson<String?>(json['label']),
      line1: serializer.fromJson<String>(json['line1']),
      line2: serializer.fromJson<String?>(json['line2']),
      city: serializer.fromJson<String?>(json['city']),
      stateName: serializer.fromJson<String?>(json['stateName']),
      stateCode: serializer.fromJson<String?>(json['stateCode']),
      pincode: serializer.fromJson<String?>(json['pincode']),
      country: serializer.fromJson<String>(json['country']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      version: serializer.fromJson<int>(json['version']),
      localRevision: serializer.fromJson<int>(json['localRevision']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'customerId': serializer.toJson<String>(customerId),
      'addressType': serializer.toJson<String>(addressType),
      'label': serializer.toJson<String?>(label),
      'line1': serializer.toJson<String>(line1),
      'line2': serializer.toJson<String?>(line2),
      'city': serializer.toJson<String?>(city),
      'stateName': serializer.toJson<String?>(stateName),
      'stateCode': serializer.toJson<String?>(stateCode),
      'pincode': serializer.toJson<String?>(pincode),
      'country': serializer.toJson<String>(country),
      'isDefault': serializer.toJson<bool>(isDefault),
      'version': serializer.toJson<int>(version),
      'localRevision': serializer.toJson<int>(localRevision),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalCustomerAddressesData copyWith(
          {String? id,
          String? businessId,
          String? customerId,
          String? addressType,
          Value<String?> label = const Value.absent(),
          String? line1,
          Value<String?> line2 = const Value.absent(),
          Value<String?> city = const Value.absent(),
          Value<String?> stateName = const Value.absent(),
          Value<String?> stateCode = const Value.absent(),
          Value<String?> pincode = const Value.absent(),
          String? country,
          bool? isDefault,
          int? version,
          int? localRevision,
          String? syncStatus,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      LocalCustomerAddressesData(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        customerId: customerId ?? this.customerId,
        addressType: addressType ?? this.addressType,
        label: label.present ? label.value : this.label,
        line1: line1 ?? this.line1,
        line2: line2.present ? line2.value : this.line2,
        city: city.present ? city.value : this.city,
        stateName: stateName.present ? stateName.value : this.stateName,
        stateCode: stateCode.present ? stateCode.value : this.stateCode,
        pincode: pincode.present ? pincode.value : this.pincode,
        country: country ?? this.country,
        isDefault: isDefault ?? this.isDefault,
        version: version ?? this.version,
        localRevision: localRevision ?? this.localRevision,
        syncStatus: syncStatus ?? this.syncStatus,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  LocalCustomerAddressesData copyWithCompanion(
      LocalCustomerAddressesCompanion data) {
    return LocalCustomerAddressesData(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      customerId:
          data.customerId.present ? data.customerId.value : this.customerId,
      addressType:
          data.addressType.present ? data.addressType.value : this.addressType,
      label: data.label.present ? data.label.value : this.label,
      line1: data.line1.present ? data.line1.value : this.line1,
      line2: data.line2.present ? data.line2.value : this.line2,
      city: data.city.present ? data.city.value : this.city,
      stateName: data.stateName.present ? data.stateName.value : this.stateName,
      stateCode: data.stateCode.present ? data.stateCode.value : this.stateCode,
      pincode: data.pincode.present ? data.pincode.value : this.pincode,
      country: data.country.present ? data.country.value : this.country,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      version: data.version.present ? data.version.value : this.version,
      localRevision: data.localRevision.present
          ? data.localRevision.value
          : this.localRevision,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalCustomerAddressesData(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('customerId: $customerId, ')
          ..write('addressType: $addressType, ')
          ..write('label: $label, ')
          ..write('line1: $line1, ')
          ..write('line2: $line2, ')
          ..write('city: $city, ')
          ..write('stateName: $stateName, ')
          ..write('stateCode: $stateCode, ')
          ..write('pincode: $pincode, ')
          ..write('country: $country, ')
          ..write('isDefault: $isDefault, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      businessId,
      customerId,
      addressType,
      label,
      line1,
      line2,
      city,
      stateName,
      stateCode,
      pincode,
      country,
      isDefault,
      version,
      localRevision,
      syncStatus,
      createdAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalCustomerAddressesData &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.customerId == this.customerId &&
          other.addressType == this.addressType &&
          other.label == this.label &&
          other.line1 == this.line1 &&
          other.line2 == this.line2 &&
          other.city == this.city &&
          other.stateName == this.stateName &&
          other.stateCode == this.stateCode &&
          other.pincode == this.pincode &&
          other.country == this.country &&
          other.isDefault == this.isDefault &&
          other.version == this.version &&
          other.localRevision == this.localRevision &&
          other.syncStatus == this.syncStatus &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class LocalCustomerAddressesCompanion
    extends UpdateCompanion<LocalCustomerAddressesData> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> customerId;
  final Value<String> addressType;
  final Value<String?> label;
  final Value<String> line1;
  final Value<String?> line2;
  final Value<String?> city;
  final Value<String?> stateName;
  final Value<String?> stateCode;
  final Value<String?> pincode;
  final Value<String> country;
  final Value<bool> isDefault;
  final Value<int> version;
  final Value<int> localRevision;
  final Value<String> syncStatus;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const LocalCustomerAddressesCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.addressType = const Value.absent(),
    this.label = const Value.absent(),
    this.line1 = const Value.absent(),
    this.line2 = const Value.absent(),
    this.city = const Value.absent(),
    this.stateName = const Value.absent(),
    this.stateCode = const Value.absent(),
    this.pincode = const Value.absent(),
    this.country = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalCustomerAddressesCompanion.insert({
    required String id,
    required String businessId,
    required String customerId,
    this.addressType = const Value.absent(),
    this.label = const Value.absent(),
    required String line1,
    this.line2 = const Value.absent(),
    this.city = const Value.absent(),
    this.stateName = const Value.absent(),
    this.stateCode = const Value.absent(),
    this.pincode = const Value.absent(),
    this.country = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        customerId = Value(customerId),
        line1 = Value(line1);
  static Insertable<LocalCustomerAddressesData> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? customerId,
    Expression<String>? addressType,
    Expression<String>? label,
    Expression<String>? line1,
    Expression<String>? line2,
    Expression<String>? city,
    Expression<String>? stateName,
    Expression<String>? stateCode,
    Expression<String>? pincode,
    Expression<String>? country,
    Expression<bool>? isDefault,
    Expression<int>? version,
    Expression<int>? localRevision,
    Expression<String>? syncStatus,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (customerId != null) 'customer_id': customerId,
      if (addressType != null) 'address_type': addressType,
      if (label != null) 'label': label,
      if (line1 != null) 'line1': line1,
      if (line2 != null) 'line2': line2,
      if (city != null) 'city': city,
      if (stateName != null) 'state_name': stateName,
      if (stateCode != null) 'state_code': stateCode,
      if (pincode != null) 'pincode': pincode,
      if (country != null) 'country': country,
      if (isDefault != null) 'is_default': isDefault,
      if (version != null) 'version': version,
      if (localRevision != null) 'local_revision': localRevision,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalCustomerAddressesCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? customerId,
      Value<String>? addressType,
      Value<String?>? label,
      Value<String>? line1,
      Value<String?>? line2,
      Value<String?>? city,
      Value<String?>? stateName,
      Value<String?>? stateCode,
      Value<String?>? pincode,
      Value<String>? country,
      Value<bool>? isDefault,
      Value<int>? version,
      Value<int>? localRevision,
      Value<String>? syncStatus,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return LocalCustomerAddressesCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      customerId: customerId ?? this.customerId,
      addressType: addressType ?? this.addressType,
      label: label ?? this.label,
      line1: line1 ?? this.line1,
      line2: line2 ?? this.line2,
      city: city ?? this.city,
      stateName: stateName ?? this.stateName,
      stateCode: stateCode ?? this.stateCode,
      pincode: pincode ?? this.pincode,
      country: country ?? this.country,
      isDefault: isDefault ?? this.isDefault,
      version: version ?? this.version,
      localRevision: localRevision ?? this.localRevision,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (addressType.present) {
      map['address_type'] = Variable<String>(addressType.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (line1.present) {
      map['line1'] = Variable<String>(line1.value);
    }
    if (line2.present) {
      map['line2'] = Variable<String>(line2.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (stateName.present) {
      map['state_name'] = Variable<String>(stateName.value);
    }
    if (stateCode.present) {
      map['state_code'] = Variable<String>(stateCode.value);
    }
    if (pincode.present) {
      map['pincode'] = Variable<String>(pincode.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (localRevision.present) {
      map['local_revision'] = Variable<int>(localRevision.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalCustomerAddressesCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('customerId: $customerId, ')
          ..write('addressType: $addressType, ')
          ..write('label: $label, ')
          ..write('line1: $line1, ')
          ..write('line2: $line2, ')
          ..write('city: $city, ')
          ..write('stateName: $stateName, ')
          ..write('stateCode: $stateCode, ')
          ..write('pincode: $pincode, ')
          ..write('country: $country, ')
          ..write('isDefault: $isDefault, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalCategoriesTable extends LocalCategories
    with TableInfo<$LocalCategoriesTable, LocalCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _parentIdMeta =
      const VerificationMeta('parentId');
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
      'parent_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _localRevisionMeta =
      const VerificationMeta('localRevision');
  @override
  late final GeneratedColumn<int> localRevision = GeneratedColumn<int>(
      'local_revision', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('SYNCED'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        name,
        description,
        parentId,
        isActive,
        version,
        localRevision,
        syncStatus,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_categories';
  @override
  VerificationContext validateIntegrity(Insertable<LocalCategory> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('parent_id')) {
      context.handle(_parentIdMeta,
          parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('local_revision')) {
      context.handle(
          _localRevisionMeta,
          localRevision.isAcceptableOrUnknown(
              data['local_revision']!, _localRevisionMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalCategory(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description']),
      parentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}parent_id']),
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      localRevision: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}local_revision'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $LocalCategoriesTable createAlias(String alias) {
    return $LocalCategoriesTable(attachedDatabase, alias);
  }
}

class LocalCategory extends DataClass implements Insertable<LocalCategory> {
  final String id;
  final String businessId;
  final String name;
  final String? description;
  final String? parentId;
  final bool isActive;
  final int version;
  final int localRevision;
  final String syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const LocalCategory(
      {required this.id,
      required this.businessId,
      required this.name,
      this.description,
      this.parentId,
      required this.isActive,
      required this.version,
      required this.localRevision,
      required this.syncStatus,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['version'] = Variable<int>(version);
    map['local_revision'] = Variable<int>(localRevision);
    map['sync_status'] = Variable<String>(syncStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  LocalCategoriesCompanion toCompanion(bool nullToAbsent) {
    return LocalCategoriesCompanion(
      id: Value(id),
      businessId: Value(businessId),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      isActive: Value(isActive),
      version: Value(version),
      localRevision: Value(localRevision),
      syncStatus: Value(syncStatus),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalCategory.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalCategory(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      version: serializer.fromJson<int>(json['version']),
      localRevision: serializer.fromJson<int>(json['localRevision']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'parentId': serializer.toJson<String?>(parentId),
      'isActive': serializer.toJson<bool>(isActive),
      'version': serializer.toJson<int>(version),
      'localRevision': serializer.toJson<int>(localRevision),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalCategory copyWith(
          {String? id,
          String? businessId,
          String? name,
          Value<String?> description = const Value.absent(),
          Value<String?> parentId = const Value.absent(),
          bool? isActive,
          int? version,
          int? localRevision,
          String? syncStatus,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      LocalCategory(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        name: name ?? this.name,
        description: description.present ? description.value : this.description,
        parentId: parentId.present ? parentId.value : this.parentId,
        isActive: isActive ?? this.isActive,
        version: version ?? this.version,
        localRevision: localRevision ?? this.localRevision,
        syncStatus: syncStatus ?? this.syncStatus,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  LocalCategory copyWithCompanion(LocalCategoriesCompanion data) {
    return LocalCategory(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      name: data.name.present ? data.name.value : this.name,
      description:
          data.description.present ? data.description.value : this.description,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      version: data.version.present ? data.version.value : this.version,
      localRevision: data.localRevision.present
          ? data.localRevision.value
          : this.localRevision,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalCategory(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('parentId: $parentId, ')
          ..write('isActive: $isActive, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      businessId,
      name,
      description,
      parentId,
      isActive,
      version,
      localRevision,
      syncStatus,
      createdAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalCategory &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.name == this.name &&
          other.description == this.description &&
          other.parentId == this.parentId &&
          other.isActive == this.isActive &&
          other.version == this.version &&
          other.localRevision == this.localRevision &&
          other.syncStatus == this.syncStatus &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class LocalCategoriesCompanion extends UpdateCompanion<LocalCategory> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> name;
  final Value<String?> description;
  final Value<String?> parentId;
  final Value<bool> isActive;
  final Value<int> version;
  final Value<int> localRevision;
  final Value<String> syncStatus;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const LocalCategoriesCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.parentId = const Value.absent(),
    this.isActive = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalCategoriesCompanion.insert({
    required String id,
    required String businessId,
    required String name,
    this.description = const Value.absent(),
    this.parentId = const Value.absent(),
    this.isActive = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        name = Value(name);
  static Insertable<LocalCategory> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? parentId,
    Expression<bool>? isActive,
    Expression<int>? version,
    Expression<int>? localRevision,
    Expression<String>? syncStatus,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (parentId != null) 'parent_id': parentId,
      if (isActive != null) 'is_active': isActive,
      if (version != null) 'version': version,
      if (localRevision != null) 'local_revision': localRevision,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalCategoriesCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? name,
      Value<String?>? description,
      Value<String?>? parentId,
      Value<bool>? isActive,
      Value<int>? version,
      Value<int>? localRevision,
      Value<String>? syncStatus,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return LocalCategoriesCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      description: description ?? this.description,
      parentId: parentId ?? this.parentId,
      isActive: isActive ?? this.isActive,
      version: version ?? this.version,
      localRevision: localRevision ?? this.localRevision,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (localRevision.present) {
      map['local_revision'] = Variable<int>(localRevision.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('parentId: $parentId, ')
          ..write('isActive: $isActive, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalUnitsTable extends LocalUnits
    with TableInfo<$LocalUnitsTable, LocalUnit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalUnitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
      'code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isSystemMeta =
      const VerificationMeta('isSystem');
  @override
  late final GeneratedColumn<bool> isSystem = GeneratedColumn<bool>(
      'is_system', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_system" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _localRevisionMeta =
      const VerificationMeta('localRevision');
  @override
  late final GeneratedColumn<int> localRevision = GeneratedColumn<int>(
      'local_revision', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('SYNCED'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        code,
        name,
        isSystem,
        isActive,
        version,
        localRevision,
        syncStatus,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_units';
  @override
  VerificationContext validateIntegrity(Insertable<LocalUnit> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
          _codeMeta, code.isAcceptableOrUnknown(data['code']!, _codeMeta));
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_system')) {
      context.handle(_isSystemMeta,
          isSystem.isAcceptableOrUnknown(data['is_system']!, _isSystemMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('local_revision')) {
      context.handle(
          _localRevisionMeta,
          localRevision.isAcceptableOrUnknown(
              data['local_revision']!, _localRevisionMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalUnit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalUnit(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id']),
      code: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}code'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      isSystem: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_system'])!,
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      localRevision: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}local_revision'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $LocalUnitsTable createAlias(String alias) {
    return $LocalUnitsTable(attachedDatabase, alias);
  }
}

class LocalUnit extends DataClass implements Insertable<LocalUnit> {
  final String id;
  final String? businessId;
  final String code;
  final String name;
  final bool isSystem;
  final bool isActive;
  final int version;
  final int localRevision;
  final String syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const LocalUnit(
      {required this.id,
      this.businessId,
      required this.code,
      required this.name,
      required this.isSystem,
      required this.isActive,
      required this.version,
      required this.localRevision,
      required this.syncStatus,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || businessId != null) {
      map['business_id'] = Variable<String>(businessId);
    }
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['is_system'] = Variable<bool>(isSystem);
    map['is_active'] = Variable<bool>(isActive);
    map['version'] = Variable<int>(version);
    map['local_revision'] = Variable<int>(localRevision);
    map['sync_status'] = Variable<String>(syncStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  LocalUnitsCompanion toCompanion(bool nullToAbsent) {
    return LocalUnitsCompanion(
      id: Value(id),
      businessId: businessId == null && nullToAbsent
          ? const Value.absent()
          : Value(businessId),
      code: Value(code),
      name: Value(name),
      isSystem: Value(isSystem),
      isActive: Value(isActive),
      version: Value(version),
      localRevision: Value(localRevision),
      syncStatus: Value(syncStatus),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalUnit.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalUnit(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String?>(json['businessId']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      isSystem: serializer.fromJson<bool>(json['isSystem']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      version: serializer.fromJson<int>(json['version']),
      localRevision: serializer.fromJson<int>(json['localRevision']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String?>(businessId),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'isSystem': serializer.toJson<bool>(isSystem),
      'isActive': serializer.toJson<bool>(isActive),
      'version': serializer.toJson<int>(version),
      'localRevision': serializer.toJson<int>(localRevision),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalUnit copyWith(
          {String? id,
          Value<String?> businessId = const Value.absent(),
          String? code,
          String? name,
          bool? isSystem,
          bool? isActive,
          int? version,
          int? localRevision,
          String? syncStatus,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      LocalUnit(
        id: id ?? this.id,
        businessId: businessId.present ? businessId.value : this.businessId,
        code: code ?? this.code,
        name: name ?? this.name,
        isSystem: isSystem ?? this.isSystem,
        isActive: isActive ?? this.isActive,
        version: version ?? this.version,
        localRevision: localRevision ?? this.localRevision,
        syncStatus: syncStatus ?? this.syncStatus,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  LocalUnit copyWithCompanion(LocalUnitsCompanion data) {
    return LocalUnit(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      isSystem: data.isSystem.present ? data.isSystem.value : this.isSystem,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      version: data.version.present ? data.version.value : this.version,
      localRevision: data.localRevision.present
          ? data.localRevision.value
          : this.localRevision,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalUnit(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('isSystem: $isSystem, ')
          ..write('isActive: $isActive, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      businessId,
      code,
      name,
      isSystem,
      isActive,
      version,
      localRevision,
      syncStatus,
      createdAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalUnit &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.code == this.code &&
          other.name == this.name &&
          other.isSystem == this.isSystem &&
          other.isActive == this.isActive &&
          other.version == this.version &&
          other.localRevision == this.localRevision &&
          other.syncStatus == this.syncStatus &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class LocalUnitsCompanion extends UpdateCompanion<LocalUnit> {
  final Value<String> id;
  final Value<String?> businessId;
  final Value<String> code;
  final Value<String> name;
  final Value<bool> isSystem;
  final Value<bool> isActive;
  final Value<int> version;
  final Value<int> localRevision;
  final Value<String> syncStatus;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const LocalUnitsCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.isActive = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalUnitsCompanion.insert({
    required String id,
    this.businessId = const Value.absent(),
    required String code,
    required String name,
    this.isSystem = const Value.absent(),
    this.isActive = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        code = Value(code),
        name = Value(name);
  static Insertable<LocalUnit> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? code,
    Expression<String>? name,
    Expression<bool>? isSystem,
    Expression<bool>? isActive,
    Expression<int>? version,
    Expression<int>? localRevision,
    Expression<String>? syncStatus,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (isSystem != null) 'is_system': isSystem,
      if (isActive != null) 'is_active': isActive,
      if (version != null) 'version': version,
      if (localRevision != null) 'local_revision': localRevision,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalUnitsCompanion copyWith(
      {Value<String>? id,
      Value<String?>? businessId,
      Value<String>? code,
      Value<String>? name,
      Value<bool>? isSystem,
      Value<bool>? isActive,
      Value<int>? version,
      Value<int>? localRevision,
      Value<String>? syncStatus,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return LocalUnitsCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      code: code ?? this.code,
      name: name ?? this.name,
      isSystem: isSystem ?? this.isSystem,
      isActive: isActive ?? this.isActive,
      version: version ?? this.version,
      localRevision: localRevision ?? this.localRevision,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isSystem.present) {
      map['is_system'] = Variable<bool>(isSystem.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (localRevision.present) {
      map['local_revision'] = Variable<int>(localRevision.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalUnitsCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('isSystem: $isSystem, ')
          ..write('isActive: $isActive, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalTaxRatesTable extends LocalTaxRates
    with TableInfo<$LocalTaxRatesTable, LocalTaxRate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalTaxRatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rateBpsMeta =
      const VerificationMeta('rateBps');
  @override
  late final GeneratedColumn<int> rateBps = GeneratedColumn<int>(
      'rate_bps', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _cgstBpsMeta =
      const VerificationMeta('cgstBps');
  @override
  late final GeneratedColumn<int> cgstBps = GeneratedColumn<int>(
      'cgst_bps', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _sgstBpsMeta =
      const VerificationMeta('sgstBps');
  @override
  late final GeneratedColumn<int> sgstBps = GeneratedColumn<int>(
      'sgst_bps', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _igstBpsMeta =
      const VerificationMeta('igstBps');
  @override
  late final GeneratedColumn<int> igstBps = GeneratedColumn<int>(
      'igst_bps', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _cessBpsMeta =
      const VerificationMeta('cessBps');
  @override
  late final GeneratedColumn<int> cessBps = GeneratedColumn<int>(
      'cess_bps', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isExemptMeta =
      const VerificationMeta('isExempt');
  @override
  late final GeneratedColumn<bool> isExempt = GeneratedColumn<bool>(
      'is_exempt', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_exempt" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isNonGstMeta =
      const VerificationMeta('isNonGst');
  @override
  late final GeneratedColumn<bool> isNonGst = GeneratedColumn<bool>(
      'is_non_gst', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_non_gst" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        name,
        rateBps,
        cgstBps,
        sgstBps,
        igstBps,
        cessBps,
        isExempt,
        isNonGst
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_tax_rates';
  @override
  VerificationContext validateIntegrity(Insertable<LocalTaxRate> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('rate_bps')) {
      context.handle(_rateBpsMeta,
          rateBps.isAcceptableOrUnknown(data['rate_bps']!, _rateBpsMeta));
    } else if (isInserting) {
      context.missing(_rateBpsMeta);
    }
    if (data.containsKey('cgst_bps')) {
      context.handle(_cgstBpsMeta,
          cgstBps.isAcceptableOrUnknown(data['cgst_bps']!, _cgstBpsMeta));
    } else if (isInserting) {
      context.missing(_cgstBpsMeta);
    }
    if (data.containsKey('sgst_bps')) {
      context.handle(_sgstBpsMeta,
          sgstBps.isAcceptableOrUnknown(data['sgst_bps']!, _sgstBpsMeta));
    } else if (isInserting) {
      context.missing(_sgstBpsMeta);
    }
    if (data.containsKey('igst_bps')) {
      context.handle(_igstBpsMeta,
          igstBps.isAcceptableOrUnknown(data['igst_bps']!, _igstBpsMeta));
    } else if (isInserting) {
      context.missing(_igstBpsMeta);
    }
    if (data.containsKey('cess_bps')) {
      context.handle(_cessBpsMeta,
          cessBps.isAcceptableOrUnknown(data['cess_bps']!, _cessBpsMeta));
    }
    if (data.containsKey('is_exempt')) {
      context.handle(_isExemptMeta,
          isExempt.isAcceptableOrUnknown(data['is_exempt']!, _isExemptMeta));
    }
    if (data.containsKey('is_non_gst')) {
      context.handle(_isNonGstMeta,
          isNonGst.isAcceptableOrUnknown(data['is_non_gst']!, _isNonGstMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalTaxRate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalTaxRate(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id']),
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      rateBps: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rate_bps'])!,
      cgstBps: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cgst_bps'])!,
      sgstBps: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sgst_bps'])!,
      igstBps: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}igst_bps'])!,
      cessBps: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cess_bps'])!,
      isExempt: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_exempt'])!,
      isNonGst: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_non_gst'])!,
    );
  }

  @override
  $LocalTaxRatesTable createAlias(String alias) {
    return $LocalTaxRatesTable(attachedDatabase, alias);
  }
}

class LocalTaxRate extends DataClass implements Insertable<LocalTaxRate> {
  final String id;
  final String? businessId;
  final String name;
  final int rateBps;
  final int cgstBps;
  final int sgstBps;
  final int igstBps;
  final int cessBps;
  final bool isExempt;
  final bool isNonGst;
  const LocalTaxRate(
      {required this.id,
      this.businessId,
      required this.name,
      required this.rateBps,
      required this.cgstBps,
      required this.sgstBps,
      required this.igstBps,
      required this.cessBps,
      required this.isExempt,
      required this.isNonGst});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || businessId != null) {
      map['business_id'] = Variable<String>(businessId);
    }
    map['name'] = Variable<String>(name);
    map['rate_bps'] = Variable<int>(rateBps);
    map['cgst_bps'] = Variable<int>(cgstBps);
    map['sgst_bps'] = Variable<int>(sgstBps);
    map['igst_bps'] = Variable<int>(igstBps);
    map['cess_bps'] = Variable<int>(cessBps);
    map['is_exempt'] = Variable<bool>(isExempt);
    map['is_non_gst'] = Variable<bool>(isNonGst);
    return map;
  }

  LocalTaxRatesCompanion toCompanion(bool nullToAbsent) {
    return LocalTaxRatesCompanion(
      id: Value(id),
      businessId: businessId == null && nullToAbsent
          ? const Value.absent()
          : Value(businessId),
      name: Value(name),
      rateBps: Value(rateBps),
      cgstBps: Value(cgstBps),
      sgstBps: Value(sgstBps),
      igstBps: Value(igstBps),
      cessBps: Value(cessBps),
      isExempt: Value(isExempt),
      isNonGst: Value(isNonGst),
    );
  }

  factory LocalTaxRate.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalTaxRate(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String?>(json['businessId']),
      name: serializer.fromJson<String>(json['name']),
      rateBps: serializer.fromJson<int>(json['rateBps']),
      cgstBps: serializer.fromJson<int>(json['cgstBps']),
      sgstBps: serializer.fromJson<int>(json['sgstBps']),
      igstBps: serializer.fromJson<int>(json['igstBps']),
      cessBps: serializer.fromJson<int>(json['cessBps']),
      isExempt: serializer.fromJson<bool>(json['isExempt']),
      isNonGst: serializer.fromJson<bool>(json['isNonGst']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String?>(businessId),
      'name': serializer.toJson<String>(name),
      'rateBps': serializer.toJson<int>(rateBps),
      'cgstBps': serializer.toJson<int>(cgstBps),
      'sgstBps': serializer.toJson<int>(sgstBps),
      'igstBps': serializer.toJson<int>(igstBps),
      'cessBps': serializer.toJson<int>(cessBps),
      'isExempt': serializer.toJson<bool>(isExempt),
      'isNonGst': serializer.toJson<bool>(isNonGst),
    };
  }

  LocalTaxRate copyWith(
          {String? id,
          Value<String?> businessId = const Value.absent(),
          String? name,
          int? rateBps,
          int? cgstBps,
          int? sgstBps,
          int? igstBps,
          int? cessBps,
          bool? isExempt,
          bool? isNonGst}) =>
      LocalTaxRate(
        id: id ?? this.id,
        businessId: businessId.present ? businessId.value : this.businessId,
        name: name ?? this.name,
        rateBps: rateBps ?? this.rateBps,
        cgstBps: cgstBps ?? this.cgstBps,
        sgstBps: sgstBps ?? this.sgstBps,
        igstBps: igstBps ?? this.igstBps,
        cessBps: cessBps ?? this.cessBps,
        isExempt: isExempt ?? this.isExempt,
        isNonGst: isNonGst ?? this.isNonGst,
      );
  LocalTaxRate copyWithCompanion(LocalTaxRatesCompanion data) {
    return LocalTaxRate(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      name: data.name.present ? data.name.value : this.name,
      rateBps: data.rateBps.present ? data.rateBps.value : this.rateBps,
      cgstBps: data.cgstBps.present ? data.cgstBps.value : this.cgstBps,
      sgstBps: data.sgstBps.present ? data.sgstBps.value : this.sgstBps,
      igstBps: data.igstBps.present ? data.igstBps.value : this.igstBps,
      cessBps: data.cessBps.present ? data.cessBps.value : this.cessBps,
      isExempt: data.isExempt.present ? data.isExempt.value : this.isExempt,
      isNonGst: data.isNonGst.present ? data.isNonGst.value : this.isNonGst,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalTaxRate(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('rateBps: $rateBps, ')
          ..write('cgstBps: $cgstBps, ')
          ..write('sgstBps: $sgstBps, ')
          ..write('igstBps: $igstBps, ')
          ..write('cessBps: $cessBps, ')
          ..write('isExempt: $isExempt, ')
          ..write('isNonGst: $isNonGst')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, businessId, name, rateBps, cgstBps,
      sgstBps, igstBps, cessBps, isExempt, isNonGst);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalTaxRate &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.name == this.name &&
          other.rateBps == this.rateBps &&
          other.cgstBps == this.cgstBps &&
          other.sgstBps == this.sgstBps &&
          other.igstBps == this.igstBps &&
          other.cessBps == this.cessBps &&
          other.isExempt == this.isExempt &&
          other.isNonGst == this.isNonGst);
}

class LocalTaxRatesCompanion extends UpdateCompanion<LocalTaxRate> {
  final Value<String> id;
  final Value<String?> businessId;
  final Value<String> name;
  final Value<int> rateBps;
  final Value<int> cgstBps;
  final Value<int> sgstBps;
  final Value<int> igstBps;
  final Value<int> cessBps;
  final Value<bool> isExempt;
  final Value<bool> isNonGst;
  final Value<int> rowid;
  const LocalTaxRatesCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.name = const Value.absent(),
    this.rateBps = const Value.absent(),
    this.cgstBps = const Value.absent(),
    this.sgstBps = const Value.absent(),
    this.igstBps = const Value.absent(),
    this.cessBps = const Value.absent(),
    this.isExempt = const Value.absent(),
    this.isNonGst = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalTaxRatesCompanion.insert({
    required String id,
    this.businessId = const Value.absent(),
    required String name,
    required int rateBps,
    required int cgstBps,
    required int sgstBps,
    required int igstBps,
    this.cessBps = const Value.absent(),
    this.isExempt = const Value.absent(),
    this.isNonGst = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        rateBps = Value(rateBps),
        cgstBps = Value(cgstBps),
        sgstBps = Value(sgstBps),
        igstBps = Value(igstBps);
  static Insertable<LocalTaxRate> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? name,
    Expression<int>? rateBps,
    Expression<int>? cgstBps,
    Expression<int>? sgstBps,
    Expression<int>? igstBps,
    Expression<int>? cessBps,
    Expression<bool>? isExempt,
    Expression<bool>? isNonGst,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (name != null) 'name': name,
      if (rateBps != null) 'rate_bps': rateBps,
      if (cgstBps != null) 'cgst_bps': cgstBps,
      if (sgstBps != null) 'sgst_bps': sgstBps,
      if (igstBps != null) 'igst_bps': igstBps,
      if (cessBps != null) 'cess_bps': cessBps,
      if (isExempt != null) 'is_exempt': isExempt,
      if (isNonGst != null) 'is_non_gst': isNonGst,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalTaxRatesCompanion copyWith(
      {Value<String>? id,
      Value<String?>? businessId,
      Value<String>? name,
      Value<int>? rateBps,
      Value<int>? cgstBps,
      Value<int>? sgstBps,
      Value<int>? igstBps,
      Value<int>? cessBps,
      Value<bool>? isExempt,
      Value<bool>? isNonGst,
      Value<int>? rowid}) {
    return LocalTaxRatesCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      rateBps: rateBps ?? this.rateBps,
      cgstBps: cgstBps ?? this.cgstBps,
      sgstBps: sgstBps ?? this.sgstBps,
      igstBps: igstBps ?? this.igstBps,
      cessBps: cessBps ?? this.cessBps,
      isExempt: isExempt ?? this.isExempt,
      isNonGst: isNonGst ?? this.isNonGst,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rateBps.present) {
      map['rate_bps'] = Variable<int>(rateBps.value);
    }
    if (cgstBps.present) {
      map['cgst_bps'] = Variable<int>(cgstBps.value);
    }
    if (sgstBps.present) {
      map['sgst_bps'] = Variable<int>(sgstBps.value);
    }
    if (igstBps.present) {
      map['igst_bps'] = Variable<int>(igstBps.value);
    }
    if (cessBps.present) {
      map['cess_bps'] = Variable<int>(cessBps.value);
    }
    if (isExempt.present) {
      map['is_exempt'] = Variable<bool>(isExempt.value);
    }
    if (isNonGst.present) {
      map['is_non_gst'] = Variable<bool>(isNonGst.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalTaxRatesCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('rateBps: $rateBps, ')
          ..write('cgstBps: $cgstBps, ')
          ..write('sgstBps: $sgstBps, ')
          ..write('igstBps: $igstBps, ')
          ..write('cessBps: $cessBps, ')
          ..write('isExempt: $isExempt, ')
          ..write('isNonGst: $isNonGst, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalProductsTable extends LocalProducts
    with TableInfo<$LocalProductsTable, LocalProduct> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
      'unit_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _taxRateIdMeta =
      const VerificationMeta('taxRateId');
  @override
  late final GeneratedColumn<String> taxRateId = GeneratedColumn<String>(
      'tax_rate_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _itemTypeMeta =
      const VerificationMeta('itemType');
  @override
  late final GeneratedColumn<String> itemType = GeneratedColumn<String>(
      'item_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PRODUCT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _skuMeta = const VerificationMeta('sku');
  @override
  late final GeneratedColumn<String> sku = GeneratedColumn<String>(
      'sku', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _hsnSacMeta = const VerificationMeta('hsnSac');
  @override
  late final GeneratedColumn<String> hsnSac = GeneratedColumn<String>(
      'hsn_sac', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _imageUrlMeta =
      const VerificationMeta('imageUrl');
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
      'image_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _purchasePricePaiseMeta =
      const VerificationMeta('purchasePricePaise');
  @override
  late final GeneratedColumn<int> purchasePricePaise = GeneratedColumn<int>(
      'purchase_price_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _sellingPricePaiseMeta =
      const VerificationMeta('sellingPricePaise');
  @override
  late final GeneratedColumn<int> sellingPricePaise = GeneratedColumn<int>(
      'selling_price_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _mrpPaiseMeta =
      const VerificationMeta('mrpPaise');
  @override
  late final GeneratedColumn<int> mrpPaise = GeneratedColumn<int>(
      'mrp_paise', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _discountBpsMeta =
      const VerificationMeta('discountBps');
  @override
  late final GeneratedColumn<int> discountBps = GeneratedColumn<int>(
      'discount_bps', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _gstRateBpsMeta =
      const VerificationMeta('gstRateBps');
  @override
  late final GeneratedColumn<int> gstRateBps = GeneratedColumn<int>(
      'gst_rate_bps', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isTaxInclusiveMeta =
      const VerificationMeta('isTaxInclusive');
  @override
  late final GeneratedColumn<bool> isTaxInclusive = GeneratedColumn<bool>(
      'is_tax_inclusive', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_tax_inclusive" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _trackInventoryMeta =
      const VerificationMeta('trackInventory');
  @override
  late final GeneratedColumn<bool> trackInventory = GeneratedColumn<bool>(
      'track_inventory', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("track_inventory" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _stockQtyMeta =
      const VerificationMeta('stockQty');
  @override
  late final GeneratedColumn<double> stockQty = GeneratedColumn<double>(
      'stock_qty', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _minStockAlertMeta =
      const VerificationMeta('minStockAlert');
  @override
  late final GeneratedColumn<double> minStockAlert = GeneratedColumn<double>(
      'min_stock_alert', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _localRevisionMeta =
      const VerificationMeta('localRevision');
  @override
  late final GeneratedColumn<int> localRevision = GeneratedColumn<int>(
      'local_revision', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('SYNCED'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        categoryId,
        unitId,
        taxRateId,
        itemType,
        name,
        description,
        sku,
        hsnSac,
        imageUrl,
        purchasePricePaise,
        sellingPricePaise,
        mrpPaise,
        discountBps,
        gstRateBps,
        isTaxInclusive,
        trackInventory,
        stockQty,
        minStockAlert,
        isActive,
        version,
        localRevision,
        syncStatus,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_products';
  @override
  VerificationContext validateIntegrity(Insertable<LocalProduct> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    }
    if (data.containsKey('unit_id')) {
      context.handle(_unitIdMeta,
          unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta));
    }
    if (data.containsKey('tax_rate_id')) {
      context.handle(
          _taxRateIdMeta,
          taxRateId.isAcceptableOrUnknown(
              data['tax_rate_id']!, _taxRateIdMeta));
    }
    if (data.containsKey('item_type')) {
      context.handle(_itemTypeMeta,
          itemType.isAcceptableOrUnknown(data['item_type']!, _itemTypeMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('sku')) {
      context.handle(
          _skuMeta, sku.isAcceptableOrUnknown(data['sku']!, _skuMeta));
    }
    if (data.containsKey('hsn_sac')) {
      context.handle(_hsnSacMeta,
          hsnSac.isAcceptableOrUnknown(data['hsn_sac']!, _hsnSacMeta));
    }
    if (data.containsKey('image_url')) {
      context.handle(_imageUrlMeta,
          imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta));
    }
    if (data.containsKey('purchase_price_paise')) {
      context.handle(
          _purchasePricePaiseMeta,
          purchasePricePaise.isAcceptableOrUnknown(
              data['purchase_price_paise']!, _purchasePricePaiseMeta));
    }
    if (data.containsKey('selling_price_paise')) {
      context.handle(
          _sellingPricePaiseMeta,
          sellingPricePaise.isAcceptableOrUnknown(
              data['selling_price_paise']!, _sellingPricePaiseMeta));
    }
    if (data.containsKey('mrp_paise')) {
      context.handle(_mrpPaiseMeta,
          mrpPaise.isAcceptableOrUnknown(data['mrp_paise']!, _mrpPaiseMeta));
    }
    if (data.containsKey('discount_bps')) {
      context.handle(
          _discountBpsMeta,
          discountBps.isAcceptableOrUnknown(
              data['discount_bps']!, _discountBpsMeta));
    }
    if (data.containsKey('gst_rate_bps')) {
      context.handle(
          _gstRateBpsMeta,
          gstRateBps.isAcceptableOrUnknown(
              data['gst_rate_bps']!, _gstRateBpsMeta));
    }
    if (data.containsKey('is_tax_inclusive')) {
      context.handle(
          _isTaxInclusiveMeta,
          isTaxInclusive.isAcceptableOrUnknown(
              data['is_tax_inclusive']!, _isTaxInclusiveMeta));
    }
    if (data.containsKey('track_inventory')) {
      context.handle(
          _trackInventoryMeta,
          trackInventory.isAcceptableOrUnknown(
              data['track_inventory']!, _trackInventoryMeta));
    }
    if (data.containsKey('stock_qty')) {
      context.handle(_stockQtyMeta,
          stockQty.isAcceptableOrUnknown(data['stock_qty']!, _stockQtyMeta));
    }
    if (data.containsKey('min_stock_alert')) {
      context.handle(
          _minStockAlertMeta,
          minStockAlert.isAcceptableOrUnknown(
              data['min_stock_alert']!, _minStockAlertMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('local_revision')) {
      context.handle(
          _localRevisionMeta,
          localRevision.isAcceptableOrUnknown(
              data['local_revision']!, _localRevisionMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalProduct map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalProduct(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id']),
      unitId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unit_id']),
      taxRateId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tax_rate_id']),
      itemType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}item_type'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description']),
      sku: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sku']),
      hsnSac: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}hsn_sac']),
      imageUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}image_url']),
      purchasePricePaise: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}purchase_price_paise'])!,
      sellingPricePaise: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}selling_price_paise'])!,
      mrpPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}mrp_paise']),
      discountBps: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}discount_bps'])!,
      gstRateBps: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}gst_rate_bps'])!,
      isTaxInclusive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_tax_inclusive'])!,
      trackInventory: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}track_inventory'])!,
      stockQty: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}stock_qty'])!,
      minStockAlert: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}min_stock_alert'])!,
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      localRevision: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}local_revision'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $LocalProductsTable createAlias(String alias) {
    return $LocalProductsTable(attachedDatabase, alias);
  }
}

class LocalProduct extends DataClass implements Insertable<LocalProduct> {
  final String id;
  final String businessId;
  final String? categoryId;
  final String? unitId;
  final String? taxRateId;
  final String itemType;
  final String name;
  final String? description;
  final String? sku;
  final String? hsnSac;
  final String? imageUrl;
  final int purchasePricePaise;
  final int sellingPricePaise;
  final int? mrpPaise;
  final int discountBps;
  final int gstRateBps;
  final bool isTaxInclusive;
  final bool trackInventory;
  final double stockQty;
  final double minStockAlert;
  final bool isActive;
  final int version;
  final int localRevision;
  final String syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const LocalProduct(
      {required this.id,
      required this.businessId,
      this.categoryId,
      this.unitId,
      this.taxRateId,
      required this.itemType,
      required this.name,
      this.description,
      this.sku,
      this.hsnSac,
      this.imageUrl,
      required this.purchasePricePaise,
      required this.sellingPricePaise,
      this.mrpPaise,
      required this.discountBps,
      required this.gstRateBps,
      required this.isTaxInclusive,
      required this.trackInventory,
      required this.stockQty,
      required this.minStockAlert,
      required this.isActive,
      required this.version,
      required this.localRevision,
      required this.syncStatus,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || unitId != null) {
      map['unit_id'] = Variable<String>(unitId);
    }
    if (!nullToAbsent || taxRateId != null) {
      map['tax_rate_id'] = Variable<String>(taxRateId);
    }
    map['item_type'] = Variable<String>(itemType);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || sku != null) {
      map['sku'] = Variable<String>(sku);
    }
    if (!nullToAbsent || hsnSac != null) {
      map['hsn_sac'] = Variable<String>(hsnSac);
    }
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['purchase_price_paise'] = Variable<int>(purchasePricePaise);
    map['selling_price_paise'] = Variable<int>(sellingPricePaise);
    if (!nullToAbsent || mrpPaise != null) {
      map['mrp_paise'] = Variable<int>(mrpPaise);
    }
    map['discount_bps'] = Variable<int>(discountBps);
    map['gst_rate_bps'] = Variable<int>(gstRateBps);
    map['is_tax_inclusive'] = Variable<bool>(isTaxInclusive);
    map['track_inventory'] = Variable<bool>(trackInventory);
    map['stock_qty'] = Variable<double>(stockQty);
    map['min_stock_alert'] = Variable<double>(minStockAlert);
    map['is_active'] = Variable<bool>(isActive);
    map['version'] = Variable<int>(version);
    map['local_revision'] = Variable<int>(localRevision);
    map['sync_status'] = Variable<String>(syncStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  LocalProductsCompanion toCompanion(bool nullToAbsent) {
    return LocalProductsCompanion(
      id: Value(id),
      businessId: Value(businessId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      unitId:
          unitId == null && nullToAbsent ? const Value.absent() : Value(unitId),
      taxRateId: taxRateId == null && nullToAbsent
          ? const Value.absent()
          : Value(taxRateId),
      itemType: Value(itemType),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      sku: sku == null && nullToAbsent ? const Value.absent() : Value(sku),
      hsnSac:
          hsnSac == null && nullToAbsent ? const Value.absent() : Value(hsnSac),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      purchasePricePaise: Value(purchasePricePaise),
      sellingPricePaise: Value(sellingPricePaise),
      mrpPaise: mrpPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(mrpPaise),
      discountBps: Value(discountBps),
      gstRateBps: Value(gstRateBps),
      isTaxInclusive: Value(isTaxInclusive),
      trackInventory: Value(trackInventory),
      stockQty: Value(stockQty),
      minStockAlert: Value(minStockAlert),
      isActive: Value(isActive),
      version: Value(version),
      localRevision: Value(localRevision),
      syncStatus: Value(syncStatus),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalProduct.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalProduct(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      unitId: serializer.fromJson<String?>(json['unitId']),
      taxRateId: serializer.fromJson<String?>(json['taxRateId']),
      itemType: serializer.fromJson<String>(json['itemType']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      sku: serializer.fromJson<String?>(json['sku']),
      hsnSac: serializer.fromJson<String?>(json['hsnSac']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      purchasePricePaise: serializer.fromJson<int>(json['purchasePricePaise']),
      sellingPricePaise: serializer.fromJson<int>(json['sellingPricePaise']),
      mrpPaise: serializer.fromJson<int?>(json['mrpPaise']),
      discountBps: serializer.fromJson<int>(json['discountBps']),
      gstRateBps: serializer.fromJson<int>(json['gstRateBps']),
      isTaxInclusive: serializer.fromJson<bool>(json['isTaxInclusive']),
      trackInventory: serializer.fromJson<bool>(json['trackInventory']),
      stockQty: serializer.fromJson<double>(json['stockQty']),
      minStockAlert: serializer.fromJson<double>(json['minStockAlert']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      version: serializer.fromJson<int>(json['version']),
      localRevision: serializer.fromJson<int>(json['localRevision']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'categoryId': serializer.toJson<String?>(categoryId),
      'unitId': serializer.toJson<String?>(unitId),
      'taxRateId': serializer.toJson<String?>(taxRateId),
      'itemType': serializer.toJson<String>(itemType),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'sku': serializer.toJson<String?>(sku),
      'hsnSac': serializer.toJson<String?>(hsnSac),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'purchasePricePaise': serializer.toJson<int>(purchasePricePaise),
      'sellingPricePaise': serializer.toJson<int>(sellingPricePaise),
      'mrpPaise': serializer.toJson<int?>(mrpPaise),
      'discountBps': serializer.toJson<int>(discountBps),
      'gstRateBps': serializer.toJson<int>(gstRateBps),
      'isTaxInclusive': serializer.toJson<bool>(isTaxInclusive),
      'trackInventory': serializer.toJson<bool>(trackInventory),
      'stockQty': serializer.toJson<double>(stockQty),
      'minStockAlert': serializer.toJson<double>(minStockAlert),
      'isActive': serializer.toJson<bool>(isActive),
      'version': serializer.toJson<int>(version),
      'localRevision': serializer.toJson<int>(localRevision),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalProduct copyWith(
          {String? id,
          String? businessId,
          Value<String?> categoryId = const Value.absent(),
          Value<String?> unitId = const Value.absent(),
          Value<String?> taxRateId = const Value.absent(),
          String? itemType,
          String? name,
          Value<String?> description = const Value.absent(),
          Value<String?> sku = const Value.absent(),
          Value<String?> hsnSac = const Value.absent(),
          Value<String?> imageUrl = const Value.absent(),
          int? purchasePricePaise,
          int? sellingPricePaise,
          Value<int?> mrpPaise = const Value.absent(),
          int? discountBps,
          int? gstRateBps,
          bool? isTaxInclusive,
          bool? trackInventory,
          double? stockQty,
          double? minStockAlert,
          bool? isActive,
          int? version,
          int? localRevision,
          String? syncStatus,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      LocalProduct(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        categoryId: categoryId.present ? categoryId.value : this.categoryId,
        unitId: unitId.present ? unitId.value : this.unitId,
        taxRateId: taxRateId.present ? taxRateId.value : this.taxRateId,
        itemType: itemType ?? this.itemType,
        name: name ?? this.name,
        description: description.present ? description.value : this.description,
        sku: sku.present ? sku.value : this.sku,
        hsnSac: hsnSac.present ? hsnSac.value : this.hsnSac,
        imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
        purchasePricePaise: purchasePricePaise ?? this.purchasePricePaise,
        sellingPricePaise: sellingPricePaise ?? this.sellingPricePaise,
        mrpPaise: mrpPaise.present ? mrpPaise.value : this.mrpPaise,
        discountBps: discountBps ?? this.discountBps,
        gstRateBps: gstRateBps ?? this.gstRateBps,
        isTaxInclusive: isTaxInclusive ?? this.isTaxInclusive,
        trackInventory: trackInventory ?? this.trackInventory,
        stockQty: stockQty ?? this.stockQty,
        minStockAlert: minStockAlert ?? this.minStockAlert,
        isActive: isActive ?? this.isActive,
        version: version ?? this.version,
        localRevision: localRevision ?? this.localRevision,
        syncStatus: syncStatus ?? this.syncStatus,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  LocalProduct copyWithCompanion(LocalProductsCompanion data) {
    return LocalProduct(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      taxRateId: data.taxRateId.present ? data.taxRateId.value : this.taxRateId,
      itemType: data.itemType.present ? data.itemType.value : this.itemType,
      name: data.name.present ? data.name.value : this.name,
      description:
          data.description.present ? data.description.value : this.description,
      sku: data.sku.present ? data.sku.value : this.sku,
      hsnSac: data.hsnSac.present ? data.hsnSac.value : this.hsnSac,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      purchasePricePaise: data.purchasePricePaise.present
          ? data.purchasePricePaise.value
          : this.purchasePricePaise,
      sellingPricePaise: data.sellingPricePaise.present
          ? data.sellingPricePaise.value
          : this.sellingPricePaise,
      mrpPaise: data.mrpPaise.present ? data.mrpPaise.value : this.mrpPaise,
      discountBps:
          data.discountBps.present ? data.discountBps.value : this.discountBps,
      gstRateBps:
          data.gstRateBps.present ? data.gstRateBps.value : this.gstRateBps,
      isTaxInclusive: data.isTaxInclusive.present
          ? data.isTaxInclusive.value
          : this.isTaxInclusive,
      trackInventory: data.trackInventory.present
          ? data.trackInventory.value
          : this.trackInventory,
      stockQty: data.stockQty.present ? data.stockQty.value : this.stockQty,
      minStockAlert: data.minStockAlert.present
          ? data.minStockAlert.value
          : this.minStockAlert,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      version: data.version.present ? data.version.value : this.version,
      localRevision: data.localRevision.present
          ? data.localRevision.value
          : this.localRevision,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalProduct(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('categoryId: $categoryId, ')
          ..write('unitId: $unitId, ')
          ..write('taxRateId: $taxRateId, ')
          ..write('itemType: $itemType, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('sku: $sku, ')
          ..write('hsnSac: $hsnSac, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('purchasePricePaise: $purchasePricePaise, ')
          ..write('sellingPricePaise: $sellingPricePaise, ')
          ..write('mrpPaise: $mrpPaise, ')
          ..write('discountBps: $discountBps, ')
          ..write('gstRateBps: $gstRateBps, ')
          ..write('isTaxInclusive: $isTaxInclusive, ')
          ..write('trackInventory: $trackInventory, ')
          ..write('stockQty: $stockQty, ')
          ..write('minStockAlert: $minStockAlert, ')
          ..write('isActive: $isActive, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        businessId,
        categoryId,
        unitId,
        taxRateId,
        itemType,
        name,
        description,
        sku,
        hsnSac,
        imageUrl,
        purchasePricePaise,
        sellingPricePaise,
        mrpPaise,
        discountBps,
        gstRateBps,
        isTaxInclusive,
        trackInventory,
        stockQty,
        minStockAlert,
        isActive,
        version,
        localRevision,
        syncStatus,
        createdAt,
        updatedAt,
        deletedAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalProduct &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.categoryId == this.categoryId &&
          other.unitId == this.unitId &&
          other.taxRateId == this.taxRateId &&
          other.itemType == this.itemType &&
          other.name == this.name &&
          other.description == this.description &&
          other.sku == this.sku &&
          other.hsnSac == this.hsnSac &&
          other.imageUrl == this.imageUrl &&
          other.purchasePricePaise == this.purchasePricePaise &&
          other.sellingPricePaise == this.sellingPricePaise &&
          other.mrpPaise == this.mrpPaise &&
          other.discountBps == this.discountBps &&
          other.gstRateBps == this.gstRateBps &&
          other.isTaxInclusive == this.isTaxInclusive &&
          other.trackInventory == this.trackInventory &&
          other.stockQty == this.stockQty &&
          other.minStockAlert == this.minStockAlert &&
          other.isActive == this.isActive &&
          other.version == this.version &&
          other.localRevision == this.localRevision &&
          other.syncStatus == this.syncStatus &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class LocalProductsCompanion extends UpdateCompanion<LocalProduct> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String?> categoryId;
  final Value<String?> unitId;
  final Value<String?> taxRateId;
  final Value<String> itemType;
  final Value<String> name;
  final Value<String?> description;
  final Value<String?> sku;
  final Value<String?> hsnSac;
  final Value<String?> imageUrl;
  final Value<int> purchasePricePaise;
  final Value<int> sellingPricePaise;
  final Value<int?> mrpPaise;
  final Value<int> discountBps;
  final Value<int> gstRateBps;
  final Value<bool> isTaxInclusive;
  final Value<bool> trackInventory;
  final Value<double> stockQty;
  final Value<double> minStockAlert;
  final Value<bool> isActive;
  final Value<int> version;
  final Value<int> localRevision;
  final Value<String> syncStatus;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const LocalProductsCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.unitId = const Value.absent(),
    this.taxRateId = const Value.absent(),
    this.itemType = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.sku = const Value.absent(),
    this.hsnSac = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.purchasePricePaise = const Value.absent(),
    this.sellingPricePaise = const Value.absent(),
    this.mrpPaise = const Value.absent(),
    this.discountBps = const Value.absent(),
    this.gstRateBps = const Value.absent(),
    this.isTaxInclusive = const Value.absent(),
    this.trackInventory = const Value.absent(),
    this.stockQty = const Value.absent(),
    this.minStockAlert = const Value.absent(),
    this.isActive = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalProductsCompanion.insert({
    required String id,
    required String businessId,
    this.categoryId = const Value.absent(),
    this.unitId = const Value.absent(),
    this.taxRateId = const Value.absent(),
    this.itemType = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.sku = const Value.absent(),
    this.hsnSac = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.purchasePricePaise = const Value.absent(),
    this.sellingPricePaise = const Value.absent(),
    this.mrpPaise = const Value.absent(),
    this.discountBps = const Value.absent(),
    this.gstRateBps = const Value.absent(),
    this.isTaxInclusive = const Value.absent(),
    this.trackInventory = const Value.absent(),
    this.stockQty = const Value.absent(),
    this.minStockAlert = const Value.absent(),
    this.isActive = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        name = Value(name);
  static Insertable<LocalProduct> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? categoryId,
    Expression<String>? unitId,
    Expression<String>? taxRateId,
    Expression<String>? itemType,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? sku,
    Expression<String>? hsnSac,
    Expression<String>? imageUrl,
    Expression<int>? purchasePricePaise,
    Expression<int>? sellingPricePaise,
    Expression<int>? mrpPaise,
    Expression<int>? discountBps,
    Expression<int>? gstRateBps,
    Expression<bool>? isTaxInclusive,
    Expression<bool>? trackInventory,
    Expression<double>? stockQty,
    Expression<double>? minStockAlert,
    Expression<bool>? isActive,
    Expression<int>? version,
    Expression<int>? localRevision,
    Expression<String>? syncStatus,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (categoryId != null) 'category_id': categoryId,
      if (unitId != null) 'unit_id': unitId,
      if (taxRateId != null) 'tax_rate_id': taxRateId,
      if (itemType != null) 'item_type': itemType,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (sku != null) 'sku': sku,
      if (hsnSac != null) 'hsn_sac': hsnSac,
      if (imageUrl != null) 'image_url': imageUrl,
      if (purchasePricePaise != null)
        'purchase_price_paise': purchasePricePaise,
      if (sellingPricePaise != null) 'selling_price_paise': sellingPricePaise,
      if (mrpPaise != null) 'mrp_paise': mrpPaise,
      if (discountBps != null) 'discount_bps': discountBps,
      if (gstRateBps != null) 'gst_rate_bps': gstRateBps,
      if (isTaxInclusive != null) 'is_tax_inclusive': isTaxInclusive,
      if (trackInventory != null) 'track_inventory': trackInventory,
      if (stockQty != null) 'stock_qty': stockQty,
      if (minStockAlert != null) 'min_stock_alert': minStockAlert,
      if (isActive != null) 'is_active': isActive,
      if (version != null) 'version': version,
      if (localRevision != null) 'local_revision': localRevision,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalProductsCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String?>? categoryId,
      Value<String?>? unitId,
      Value<String?>? taxRateId,
      Value<String>? itemType,
      Value<String>? name,
      Value<String?>? description,
      Value<String?>? sku,
      Value<String?>? hsnSac,
      Value<String?>? imageUrl,
      Value<int>? purchasePricePaise,
      Value<int>? sellingPricePaise,
      Value<int?>? mrpPaise,
      Value<int>? discountBps,
      Value<int>? gstRateBps,
      Value<bool>? isTaxInclusive,
      Value<bool>? trackInventory,
      Value<double>? stockQty,
      Value<double>? minStockAlert,
      Value<bool>? isActive,
      Value<int>? version,
      Value<int>? localRevision,
      Value<String>? syncStatus,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return LocalProductsCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      categoryId: categoryId ?? this.categoryId,
      unitId: unitId ?? this.unitId,
      taxRateId: taxRateId ?? this.taxRateId,
      itemType: itemType ?? this.itemType,
      name: name ?? this.name,
      description: description ?? this.description,
      sku: sku ?? this.sku,
      hsnSac: hsnSac ?? this.hsnSac,
      imageUrl: imageUrl ?? this.imageUrl,
      purchasePricePaise: purchasePricePaise ?? this.purchasePricePaise,
      sellingPricePaise: sellingPricePaise ?? this.sellingPricePaise,
      mrpPaise: mrpPaise ?? this.mrpPaise,
      discountBps: discountBps ?? this.discountBps,
      gstRateBps: gstRateBps ?? this.gstRateBps,
      isTaxInclusive: isTaxInclusive ?? this.isTaxInclusive,
      trackInventory: trackInventory ?? this.trackInventory,
      stockQty: stockQty ?? this.stockQty,
      minStockAlert: minStockAlert ?? this.minStockAlert,
      isActive: isActive ?? this.isActive,
      version: version ?? this.version,
      localRevision: localRevision ?? this.localRevision,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (taxRateId.present) {
      map['tax_rate_id'] = Variable<String>(taxRateId.value);
    }
    if (itemType.present) {
      map['item_type'] = Variable<String>(itemType.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (sku.present) {
      map['sku'] = Variable<String>(sku.value);
    }
    if (hsnSac.present) {
      map['hsn_sac'] = Variable<String>(hsnSac.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (purchasePricePaise.present) {
      map['purchase_price_paise'] = Variable<int>(purchasePricePaise.value);
    }
    if (sellingPricePaise.present) {
      map['selling_price_paise'] = Variable<int>(sellingPricePaise.value);
    }
    if (mrpPaise.present) {
      map['mrp_paise'] = Variable<int>(mrpPaise.value);
    }
    if (discountBps.present) {
      map['discount_bps'] = Variable<int>(discountBps.value);
    }
    if (gstRateBps.present) {
      map['gst_rate_bps'] = Variable<int>(gstRateBps.value);
    }
    if (isTaxInclusive.present) {
      map['is_tax_inclusive'] = Variable<bool>(isTaxInclusive.value);
    }
    if (trackInventory.present) {
      map['track_inventory'] = Variable<bool>(trackInventory.value);
    }
    if (stockQty.present) {
      map['stock_qty'] = Variable<double>(stockQty.value);
    }
    if (minStockAlert.present) {
      map['min_stock_alert'] = Variable<double>(minStockAlert.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (localRevision.present) {
      map['local_revision'] = Variable<int>(localRevision.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalProductsCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('categoryId: $categoryId, ')
          ..write('unitId: $unitId, ')
          ..write('taxRateId: $taxRateId, ')
          ..write('itemType: $itemType, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('sku: $sku, ')
          ..write('hsnSac: $hsnSac, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('purchasePricePaise: $purchasePricePaise, ')
          ..write('sellingPricePaise: $sellingPricePaise, ')
          ..write('mrpPaise: $mrpPaise, ')
          ..write('discountBps: $discountBps, ')
          ..write('gstRateBps: $gstRateBps, ')
          ..write('isTaxInclusive: $isTaxInclusive, ')
          ..write('trackInventory: $trackInventory, ')
          ..write('stockQty: $stockQty, ')
          ..write('minStockAlert: $minStockAlert, ')
          ..write('isActive: $isActive, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalProductBarcodesTable extends LocalProductBarcodes
    with TableInfo<$LocalProductBarcodesTable, LocalProductBarcode> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalProductBarcodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _productIdMeta =
      const VerificationMeta('productId');
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
      'product_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES local_products (id) ON DELETE CASCADE'));
  static const VerificationMeta _barcodeMeta =
      const VerificationMeta('barcode');
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
      'barcode', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _barcodeTypeMeta =
      const VerificationMeta('barcodeType');
  @override
  late final GeneratedColumn<String> barcodeType = GeneratedColumn<String>(
      'barcode_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('CODE128'));
  static const VerificationMeta _isPrimaryMeta =
      const VerificationMeta('isPrimary');
  @override
  late final GeneratedColumn<bool> isPrimary = GeneratedColumn<bool>(
      'is_primary', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_primary" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _localRevisionMeta =
      const VerificationMeta('localRevision');
  @override
  late final GeneratedColumn<int> localRevision = GeneratedColumn<int>(
      'local_revision', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('SYNCED'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        productId,
        barcode,
        barcodeType,
        isPrimary,
        localRevision,
        syncStatus,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_product_barcodes';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalProductBarcode> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(_productIdMeta,
          productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta));
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('barcode')) {
      context.handle(_barcodeMeta,
          barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta));
    } else if (isInserting) {
      context.missing(_barcodeMeta);
    }
    if (data.containsKey('barcode_type')) {
      context.handle(
          _barcodeTypeMeta,
          barcodeType.isAcceptableOrUnknown(
              data['barcode_type']!, _barcodeTypeMeta));
    }
    if (data.containsKey('is_primary')) {
      context.handle(_isPrimaryMeta,
          isPrimary.isAcceptableOrUnknown(data['is_primary']!, _isPrimaryMeta));
    }
    if (data.containsKey('local_revision')) {
      context.handle(
          _localRevisionMeta,
          localRevision.isAcceptableOrUnknown(
              data['local_revision']!, _localRevisionMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalProductBarcode map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalProductBarcode(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      productId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}product_id'])!,
      barcode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}barcode'])!,
      barcodeType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}barcode_type'])!,
      isPrimary: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_primary'])!,
      localRevision: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}local_revision'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LocalProductBarcodesTable createAlias(String alias) {
    return $LocalProductBarcodesTable(attachedDatabase, alias);
  }
}

class LocalProductBarcode extends DataClass
    implements Insertable<LocalProductBarcode> {
  final String id;
  final String businessId;
  final String productId;
  final String barcode;
  final String barcodeType;
  final bool isPrimary;
  final int localRevision;
  final String syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  const LocalProductBarcode(
      {required this.id,
      required this.businessId,
      required this.productId,
      required this.barcode,
      required this.barcodeType,
      required this.isPrimary,
      required this.localRevision,
      required this.syncStatus,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['product_id'] = Variable<String>(productId);
    map['barcode'] = Variable<String>(barcode);
    map['barcode_type'] = Variable<String>(barcodeType);
    map['is_primary'] = Variable<bool>(isPrimary);
    map['local_revision'] = Variable<int>(localRevision);
    map['sync_status'] = Variable<String>(syncStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalProductBarcodesCompanion toCompanion(bool nullToAbsent) {
    return LocalProductBarcodesCompanion(
      id: Value(id),
      businessId: Value(businessId),
      productId: Value(productId),
      barcode: Value(barcode),
      barcodeType: Value(barcodeType),
      isPrimary: Value(isPrimary),
      localRevision: Value(localRevision),
      syncStatus: Value(syncStatus),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalProductBarcode.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalProductBarcode(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      productId: serializer.fromJson<String>(json['productId']),
      barcode: serializer.fromJson<String>(json['barcode']),
      barcodeType: serializer.fromJson<String>(json['barcodeType']),
      isPrimary: serializer.fromJson<bool>(json['isPrimary']),
      localRevision: serializer.fromJson<int>(json['localRevision']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'productId': serializer.toJson<String>(productId),
      'barcode': serializer.toJson<String>(barcode),
      'barcodeType': serializer.toJson<String>(barcodeType),
      'isPrimary': serializer.toJson<bool>(isPrimary),
      'localRevision': serializer.toJson<int>(localRevision),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LocalProductBarcode copyWith(
          {String? id,
          String? businessId,
          String? productId,
          String? barcode,
          String? barcodeType,
          bool? isPrimary,
          int? localRevision,
          String? syncStatus,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      LocalProductBarcode(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        productId: productId ?? this.productId,
        barcode: barcode ?? this.barcode,
        barcodeType: barcodeType ?? this.barcodeType,
        isPrimary: isPrimary ?? this.isPrimary,
        localRevision: localRevision ?? this.localRevision,
        syncStatus: syncStatus ?? this.syncStatus,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  LocalProductBarcode copyWithCompanion(LocalProductBarcodesCompanion data) {
    return LocalProductBarcode(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      productId: data.productId.present ? data.productId.value : this.productId,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      barcodeType:
          data.barcodeType.present ? data.barcodeType.value : this.barcodeType,
      isPrimary: data.isPrimary.present ? data.isPrimary.value : this.isPrimary,
      localRevision: data.localRevision.present
          ? data.localRevision.value
          : this.localRevision,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalProductBarcode(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('productId: $productId, ')
          ..write('barcode: $barcode, ')
          ..write('barcodeType: $barcodeType, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, businessId, productId, barcode,
      barcodeType, isPrimary, localRevision, syncStatus, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalProductBarcode &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.productId == this.productId &&
          other.barcode == this.barcode &&
          other.barcodeType == this.barcodeType &&
          other.isPrimary == this.isPrimary &&
          other.localRevision == this.localRevision &&
          other.syncStatus == this.syncStatus &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LocalProductBarcodesCompanion
    extends UpdateCompanion<LocalProductBarcode> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> productId;
  final Value<String> barcode;
  final Value<String> barcodeType;
  final Value<bool> isPrimary;
  final Value<int> localRevision;
  final Value<String> syncStatus;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LocalProductBarcodesCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.productId = const Value.absent(),
    this.barcode = const Value.absent(),
    this.barcodeType = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalProductBarcodesCompanion.insert({
    required String id,
    required String businessId,
    required String productId,
    required String barcode,
    this.barcodeType = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        productId = Value(productId),
        barcode = Value(barcode);
  static Insertable<LocalProductBarcode> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? productId,
    Expression<String>? barcode,
    Expression<String>? barcodeType,
    Expression<bool>? isPrimary,
    Expression<int>? localRevision,
    Expression<String>? syncStatus,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (productId != null) 'product_id': productId,
      if (barcode != null) 'barcode': barcode,
      if (barcodeType != null) 'barcode_type': barcodeType,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (localRevision != null) 'local_revision': localRevision,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalProductBarcodesCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? productId,
      Value<String>? barcode,
      Value<String>? barcodeType,
      Value<bool>? isPrimary,
      Value<int>? localRevision,
      Value<String>? syncStatus,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return LocalProductBarcodesCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      productId: productId ?? this.productId,
      barcode: barcode ?? this.barcode,
      barcodeType: barcodeType ?? this.barcodeType,
      isPrimary: isPrimary ?? this.isPrimary,
      localRevision: localRevision ?? this.localRevision,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (barcodeType.present) {
      map['barcode_type'] = Variable<String>(barcodeType.value);
    }
    if (isPrimary.present) {
      map['is_primary'] = Variable<bool>(isPrimary.value);
    }
    if (localRevision.present) {
      map['local_revision'] = Variable<int>(localRevision.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalProductBarcodesCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('productId: $productId, ')
          ..write('barcode: $barcode, ')
          ..write('barcodeType: $barcodeType, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalInvoicesTable extends LocalInvoices
    with TableInfo<$LocalInvoicesTable, LocalInvoice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalInvoicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _customerIdMeta =
      const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
      'customer_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdByMeta =
      const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
      'created_by', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _deviceIdMeta =
      const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
      'device_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _invoiceTypeMeta =
      const VerificationMeta('invoiceType');
  @override
  late final GeneratedColumn<String> invoiceType = GeneratedColumn<String>(
      'invoice_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('GST_TAX_INVOICE'));
  static const VerificationMeta _invoiceNumberMeta =
      const VerificationMeta('invoiceNumber');
  @override
  late final GeneratedColumn<String> invoiceNumber = GeneratedColumn<String>(
      'invoice_number', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _tempLocalNumberMeta =
      const VerificationMeta('tempLocalNumber');
  @override
  late final GeneratedColumn<String> tempLocalNumber = GeneratedColumn<String>(
      'temp_local_number', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _financialYearMeta =
      const VerificationMeta('financialYear');
  @override
  late final GeneratedColumn<String> financialYear = GeneratedColumn<String>(
      'financial_year', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('2026-27'));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('DRAFT'));
  static const VerificationMeta _issueDateMeta =
      const VerificationMeta('issueDate');
  @override
  late final GeneratedColumn<DateTime> issueDate = GeneratedColumn<DateTime>(
      'issue_date', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _dueDateMeta =
      const VerificationMeta('dueDate');
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
      'due_date', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _placeOfSupplyStateMeta =
      const VerificationMeta('placeOfSupplyState');
  @override
  late final GeneratedColumn<String> placeOfSupplyState =
      GeneratedColumn<String>('place_of_supply_state', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isInterStateMeta =
      const VerificationMeta('isInterState');
  @override
  late final GeneratedColumn<bool> isInterState = GeneratedColumn<bool>(
      'is_inter_state', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_inter_state" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isReverseChargeMeta =
      const VerificationMeta('isReverseCharge');
  @override
  late final GeneratedColumn<bool> isReverseCharge = GeneratedColumn<bool>(
      'is_reverse_charge', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_reverse_charge" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isTaxInclusiveMeta =
      const VerificationMeta('isTaxInclusive');
  @override
  late final GeneratedColumn<bool> isTaxInclusive = GeneratedColumn<bool>(
      'is_tax_inclusive', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_tax_inclusive" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _subtotalPaiseMeta =
      const VerificationMeta('subtotalPaise');
  @override
  late final GeneratedColumn<int> subtotalPaise = GeneratedColumn<int>(
      'subtotal_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _itemDiscountPaiseMeta =
      const VerificationMeta('itemDiscountPaise');
  @override
  late final GeneratedColumn<int> itemDiscountPaise = GeneratedColumn<int>(
      'item_discount_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _discountTypeMeta =
      const VerificationMeta('discountType');
  @override
  late final GeneratedColumn<String> discountType = GeneratedColumn<String>(
      'discount_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('AMOUNT'));
  static const VerificationMeta _discountValueMeta =
      const VerificationMeta('discountValue');
  @override
  late final GeneratedColumn<int> discountValue = GeneratedColumn<int>(
      'discount_value', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _invoiceDiscountPaiseMeta =
      const VerificationMeta('invoiceDiscountPaise');
  @override
  late final GeneratedColumn<int> invoiceDiscountPaise = GeneratedColumn<int>(
      'invoice_discount_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _taxablePaiseMeta =
      const VerificationMeta('taxablePaise');
  @override
  late final GeneratedColumn<int> taxablePaise = GeneratedColumn<int>(
      'taxable_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _cgstPaiseMeta =
      const VerificationMeta('cgstPaise');
  @override
  late final GeneratedColumn<int> cgstPaise = GeneratedColumn<int>(
      'cgst_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _sgstPaiseMeta =
      const VerificationMeta('sgstPaise');
  @override
  late final GeneratedColumn<int> sgstPaise = GeneratedColumn<int>(
      'sgst_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _igstPaiseMeta =
      const VerificationMeta('igstPaise');
  @override
  late final GeneratedColumn<int> igstPaise = GeneratedColumn<int>(
      'igst_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _shippingPaiseMeta =
      const VerificationMeta('shippingPaise');
  @override
  late final GeneratedColumn<int> shippingPaise = GeneratedColumn<int>(
      'shipping_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _otherChargesPaiseMeta =
      const VerificationMeta('otherChargesPaise');
  @override
  late final GeneratedColumn<int> otherChargesPaise = GeneratedColumn<int>(
      'other_charges_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _roundOffPaiseMeta =
      const VerificationMeta('roundOffPaise');
  @override
  late final GeneratedColumn<int> roundOffPaise = GeneratedColumn<int>(
      'round_off_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _grandTotalPaiseMeta =
      const VerificationMeta('grandTotalPaise');
  @override
  late final GeneratedColumn<int> grandTotalPaise = GeneratedColumn<int>(
      'grand_total_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _paidPaiseMeta =
      const VerificationMeta('paidPaise');
  @override
  late final GeneratedColumn<int> paidPaise = GeneratedColumn<int>(
      'paid_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _balancePaiseMeta =
      const VerificationMeta('balancePaise');
  @override
  late final GeneratedColumn<int> balancePaise = GeneratedColumn<int>(
      'balance_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _termsMeta = const VerificationMeta('terms');
  @override
  late final GeneratedColumn<String> terms = GeneratedColumn<String>(
      'terms', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _validityDateMeta =
      const VerificationMeta('validityDate');
  @override
  late final GeneratedColumn<DateTime> validityDate = GeneratedColumn<DateTime>(
      'validity_date', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _referenceInvoiceIdMeta =
      const VerificationMeta('referenceInvoiceId');
  @override
  late final GeneratedColumn<String> referenceInvoiceId =
      GeneratedColumn<String>('reference_invoice_id', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _convertedFromIdMeta =
      const VerificationMeta('convertedFromId');
  @override
  late final GeneratedColumn<String> convertedFromId = GeneratedColumn<String>(
      'converted_from_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _creditDebitReasonMeta =
      const VerificationMeta('creditDebitReason');
  @override
  late final GeneratedColumn<String> creditDebitReason =
      GeneratedColumn<String>('credit_debit_reason', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _customerSnapshotJsonMeta =
      const VerificationMeta('customerSnapshotJson');
  @override
  late final GeneratedColumn<String> customerSnapshotJson =
      GeneratedColumn<String>('customer_snapshot_json', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _businessSnapshotJsonMeta =
      const VerificationMeta('businessSnapshotJson');
  @override
  late final GeneratedColumn<String> businessSnapshotJson =
      GeneratedColumn<String>('business_snapshot_json', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _templateSnapshotJsonMeta =
      const VerificationMeta('templateSnapshotJson');
  @override
  late final GeneratedColumn<String> templateSnapshotJson =
      GeneratedColumn<String>('template_snapshot_json', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _taxSummaryJsonMeta =
      const VerificationMeta('taxSummaryJson');
  @override
  late final GeneratedColumn<String> taxSummaryJson = GeneratedColumn<String>(
      'tax_summary_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _finalizedAtMeta =
      const VerificationMeta('finalizedAt');
  @override
  late final GeneratedColumn<DateTime> finalizedAt = GeneratedColumn<DateTime>(
      'finalized_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _cancelledAtMeta =
      const VerificationMeta('cancelledAt');
  @override
  late final GeneratedColumn<DateTime> cancelledAt = GeneratedColumn<DateTime>(
      'cancelled_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _cancelReasonMeta =
      const VerificationMeta('cancelReason');
  @override
  late final GeneratedColumn<String> cancelReason = GeneratedColumn<String>(
      'cancel_reason', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _localRevisionMeta =
      const VerificationMeta('localRevision');
  @override
  late final GeneratedColumn<int> localRevision = GeneratedColumn<int>(
      'local_revision', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDING'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        customerId,
        createdBy,
        deviceId,
        invoiceType,
        invoiceNumber,
        tempLocalNumber,
        financialYear,
        status,
        issueDate,
        dueDate,
        placeOfSupplyState,
        isInterState,
        isReverseCharge,
        isTaxInclusive,
        subtotalPaise,
        itemDiscountPaise,
        discountType,
        discountValue,
        invoiceDiscountPaise,
        taxablePaise,
        cgstPaise,
        sgstPaise,
        igstPaise,
        shippingPaise,
        otherChargesPaise,
        roundOffPaise,
        grandTotalPaise,
        paidPaise,
        balancePaise,
        notes,
        terms,
        validityDate,
        referenceInvoiceId,
        convertedFromId,
        creditDebitReason,
        customerSnapshotJson,
        businessSnapshotJson,
        templateSnapshotJson,
        taxSummaryJson,
        finalizedAt,
        cancelledAt,
        cancelReason,
        version,
        localRevision,
        syncStatus,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_invoices';
  @override
  VerificationContext validateIntegrity(Insertable<LocalInvoice> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
          _customerIdMeta,
          customerId.isAcceptableOrUnknown(
              data['customer_id']!, _customerIdMeta));
    }
    if (data.containsKey('created_by')) {
      context.handle(_createdByMeta,
          createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta));
    }
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta,
          deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    }
    if (data.containsKey('invoice_type')) {
      context.handle(
          _invoiceTypeMeta,
          invoiceType.isAcceptableOrUnknown(
              data['invoice_type']!, _invoiceTypeMeta));
    }
    if (data.containsKey('invoice_number')) {
      context.handle(
          _invoiceNumberMeta,
          invoiceNumber.isAcceptableOrUnknown(
              data['invoice_number']!, _invoiceNumberMeta));
    }
    if (data.containsKey('temp_local_number')) {
      context.handle(
          _tempLocalNumberMeta,
          tempLocalNumber.isAcceptableOrUnknown(
              data['temp_local_number']!, _tempLocalNumberMeta));
    } else if (isInserting) {
      context.missing(_tempLocalNumberMeta);
    }
    if (data.containsKey('financial_year')) {
      context.handle(
          _financialYearMeta,
          financialYear.isAcceptableOrUnknown(
              data['financial_year']!, _financialYearMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('issue_date')) {
      context.handle(_issueDateMeta,
          issueDate.isAcceptableOrUnknown(data['issue_date']!, _issueDateMeta));
    }
    if (data.containsKey('due_date')) {
      context.handle(_dueDateMeta,
          dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta));
    }
    if (data.containsKey('place_of_supply_state')) {
      context.handle(
          _placeOfSupplyStateMeta,
          placeOfSupplyState.isAcceptableOrUnknown(
              data['place_of_supply_state']!, _placeOfSupplyStateMeta));
    }
    if (data.containsKey('is_inter_state')) {
      context.handle(
          _isInterStateMeta,
          isInterState.isAcceptableOrUnknown(
              data['is_inter_state']!, _isInterStateMeta));
    }
    if (data.containsKey('is_reverse_charge')) {
      context.handle(
          _isReverseChargeMeta,
          isReverseCharge.isAcceptableOrUnknown(
              data['is_reverse_charge']!, _isReverseChargeMeta));
    }
    if (data.containsKey('is_tax_inclusive')) {
      context.handle(
          _isTaxInclusiveMeta,
          isTaxInclusive.isAcceptableOrUnknown(
              data['is_tax_inclusive']!, _isTaxInclusiveMeta));
    }
    if (data.containsKey('subtotal_paise')) {
      context.handle(
          _subtotalPaiseMeta,
          subtotalPaise.isAcceptableOrUnknown(
              data['subtotal_paise']!, _subtotalPaiseMeta));
    }
    if (data.containsKey('item_discount_paise')) {
      context.handle(
          _itemDiscountPaiseMeta,
          itemDiscountPaise.isAcceptableOrUnknown(
              data['item_discount_paise']!, _itemDiscountPaiseMeta));
    }
    if (data.containsKey('discount_type')) {
      context.handle(
          _discountTypeMeta,
          discountType.isAcceptableOrUnknown(
              data['discount_type']!, _discountTypeMeta));
    }
    if (data.containsKey('discount_value')) {
      context.handle(
          _discountValueMeta,
          discountValue.isAcceptableOrUnknown(
              data['discount_value']!, _discountValueMeta));
    }
    if (data.containsKey('invoice_discount_paise')) {
      context.handle(
          _invoiceDiscountPaiseMeta,
          invoiceDiscountPaise.isAcceptableOrUnknown(
              data['invoice_discount_paise']!, _invoiceDiscountPaiseMeta));
    }
    if (data.containsKey('taxable_paise')) {
      context.handle(
          _taxablePaiseMeta,
          taxablePaise.isAcceptableOrUnknown(
              data['taxable_paise']!, _taxablePaiseMeta));
    }
    if (data.containsKey('cgst_paise')) {
      context.handle(_cgstPaiseMeta,
          cgstPaise.isAcceptableOrUnknown(data['cgst_paise']!, _cgstPaiseMeta));
    }
    if (data.containsKey('sgst_paise')) {
      context.handle(_sgstPaiseMeta,
          sgstPaise.isAcceptableOrUnknown(data['sgst_paise']!, _sgstPaiseMeta));
    }
    if (data.containsKey('igst_paise')) {
      context.handle(_igstPaiseMeta,
          igstPaise.isAcceptableOrUnknown(data['igst_paise']!, _igstPaiseMeta));
    }
    if (data.containsKey('shipping_paise')) {
      context.handle(
          _shippingPaiseMeta,
          shippingPaise.isAcceptableOrUnknown(
              data['shipping_paise']!, _shippingPaiseMeta));
    }
    if (data.containsKey('other_charges_paise')) {
      context.handle(
          _otherChargesPaiseMeta,
          otherChargesPaise.isAcceptableOrUnknown(
              data['other_charges_paise']!, _otherChargesPaiseMeta));
    }
    if (data.containsKey('round_off_paise')) {
      context.handle(
          _roundOffPaiseMeta,
          roundOffPaise.isAcceptableOrUnknown(
              data['round_off_paise']!, _roundOffPaiseMeta));
    }
    if (data.containsKey('grand_total_paise')) {
      context.handle(
          _grandTotalPaiseMeta,
          grandTotalPaise.isAcceptableOrUnknown(
              data['grand_total_paise']!, _grandTotalPaiseMeta));
    }
    if (data.containsKey('paid_paise')) {
      context.handle(_paidPaiseMeta,
          paidPaise.isAcceptableOrUnknown(data['paid_paise']!, _paidPaiseMeta));
    }
    if (data.containsKey('balance_paise')) {
      context.handle(
          _balancePaiseMeta,
          balancePaise.isAcceptableOrUnknown(
              data['balance_paise']!, _balancePaiseMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('terms')) {
      context.handle(
          _termsMeta, terms.isAcceptableOrUnknown(data['terms']!, _termsMeta));
    }
    if (data.containsKey('validity_date')) {
      context.handle(
          _validityDateMeta,
          validityDate.isAcceptableOrUnknown(
              data['validity_date']!, _validityDateMeta));
    }
    if (data.containsKey('reference_invoice_id')) {
      context.handle(
          _referenceInvoiceIdMeta,
          referenceInvoiceId.isAcceptableOrUnknown(
              data['reference_invoice_id']!, _referenceInvoiceIdMeta));
    }
    if (data.containsKey('converted_from_id')) {
      context.handle(
          _convertedFromIdMeta,
          convertedFromId.isAcceptableOrUnknown(
              data['converted_from_id']!, _convertedFromIdMeta));
    }
    if (data.containsKey('credit_debit_reason')) {
      context.handle(
          _creditDebitReasonMeta,
          creditDebitReason.isAcceptableOrUnknown(
              data['credit_debit_reason']!, _creditDebitReasonMeta));
    }
    if (data.containsKey('customer_snapshot_json')) {
      context.handle(
          _customerSnapshotJsonMeta,
          customerSnapshotJson.isAcceptableOrUnknown(
              data['customer_snapshot_json']!, _customerSnapshotJsonMeta));
    }
    if (data.containsKey('business_snapshot_json')) {
      context.handle(
          _businessSnapshotJsonMeta,
          businessSnapshotJson.isAcceptableOrUnknown(
              data['business_snapshot_json']!, _businessSnapshotJsonMeta));
    }
    if (data.containsKey('template_snapshot_json')) {
      context.handle(
          _templateSnapshotJsonMeta,
          templateSnapshotJson.isAcceptableOrUnknown(
              data['template_snapshot_json']!, _templateSnapshotJsonMeta));
    }
    if (data.containsKey('tax_summary_json')) {
      context.handle(
          _taxSummaryJsonMeta,
          taxSummaryJson.isAcceptableOrUnknown(
              data['tax_summary_json']!, _taxSummaryJsonMeta));
    }
    if (data.containsKey('finalized_at')) {
      context.handle(
          _finalizedAtMeta,
          finalizedAt.isAcceptableOrUnknown(
              data['finalized_at']!, _finalizedAtMeta));
    }
    if (data.containsKey('cancelled_at')) {
      context.handle(
          _cancelledAtMeta,
          cancelledAt.isAcceptableOrUnknown(
              data['cancelled_at']!, _cancelledAtMeta));
    }
    if (data.containsKey('cancel_reason')) {
      context.handle(
          _cancelReasonMeta,
          cancelReason.isAcceptableOrUnknown(
              data['cancel_reason']!, _cancelReasonMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('local_revision')) {
      context.handle(
          _localRevisionMeta,
          localRevision.isAcceptableOrUnknown(
              data['local_revision']!, _localRevisionMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalInvoice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalInvoice(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      customerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}customer_id']),
      createdBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_by']),
      deviceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_id']),
      invoiceType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}invoice_type'])!,
      invoiceNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}invoice_number']),
      tempLocalNumber: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}temp_local_number'])!,
      financialYear: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}financial_year'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      issueDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}issue_date'])!,
      dueDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}due_date']),
      placeOfSupplyState: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}place_of_supply_state']),
      isInterState: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_inter_state'])!,
      isReverseCharge: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}is_reverse_charge'])!,
      isTaxInclusive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_tax_inclusive'])!,
      subtotalPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}subtotal_paise'])!,
      itemDiscountPaise: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}item_discount_paise'])!,
      discountType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}discount_type'])!,
      discountValue: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}discount_value'])!,
      invoiceDiscountPaise: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}invoice_discount_paise'])!,
      taxablePaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}taxable_paise'])!,
      cgstPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cgst_paise'])!,
      sgstPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sgst_paise'])!,
      igstPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}igst_paise'])!,
      shippingPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}shipping_paise'])!,
      otherChargesPaise: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}other_charges_paise'])!,
      roundOffPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}round_off_paise'])!,
      grandTotalPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}grand_total_paise'])!,
      paidPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}paid_paise'])!,
      balancePaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}balance_paise'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      terms: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}terms']),
      validityDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}validity_date']),
      referenceInvoiceId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}reference_invoice_id']),
      convertedFromId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}converted_from_id']),
      creditDebitReason: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}credit_debit_reason']),
      customerSnapshotJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}customer_snapshot_json']),
      businessSnapshotJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}business_snapshot_json']),
      templateSnapshotJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}template_snapshot_json']),
      taxSummaryJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}tax_summary_json']),
      finalizedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}finalized_at']),
      cancelledAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}cancelled_at']),
      cancelReason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cancel_reason']),
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      localRevision: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}local_revision'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $LocalInvoicesTable createAlias(String alias) {
    return $LocalInvoicesTable(attachedDatabase, alias);
  }
}

class LocalInvoice extends DataClass implements Insertable<LocalInvoice> {
  final String id;
  final String businessId;
  final String? customerId;
  final String? createdBy;
  final String? deviceId;
  final String invoiceType;
  final String? invoiceNumber;
  final String tempLocalNumber;
  final String financialYear;
  final String status;
  final DateTime issueDate;
  final DateTime? dueDate;
  final String? placeOfSupplyState;
  final bool isInterState;
  final bool isReverseCharge;
  final bool isTaxInclusive;
  final int subtotalPaise;
  final int itemDiscountPaise;
  final String discountType;
  final int discountValue;
  final int invoiceDiscountPaise;
  final int taxablePaise;
  final int cgstPaise;
  final int sgstPaise;
  final int igstPaise;
  final int shippingPaise;
  final int otherChargesPaise;
  final int roundOffPaise;
  final int grandTotalPaise;
  final int paidPaise;
  final int balancePaise;
  final String? notes;
  final String? terms;
  final DateTime? validityDate;
  final String? referenceInvoiceId;
  final String? convertedFromId;
  final String? creditDebitReason;
  final String? customerSnapshotJson;
  final String? businessSnapshotJson;
  final String? templateSnapshotJson;
  final String? taxSummaryJson;
  final DateTime? finalizedAt;
  final DateTime? cancelledAt;
  final String? cancelReason;
  final int version;
  final int localRevision;
  final String syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const LocalInvoice(
      {required this.id,
      required this.businessId,
      this.customerId,
      this.createdBy,
      this.deviceId,
      required this.invoiceType,
      this.invoiceNumber,
      required this.tempLocalNumber,
      required this.financialYear,
      required this.status,
      required this.issueDate,
      this.dueDate,
      this.placeOfSupplyState,
      required this.isInterState,
      required this.isReverseCharge,
      required this.isTaxInclusive,
      required this.subtotalPaise,
      required this.itemDiscountPaise,
      required this.discountType,
      required this.discountValue,
      required this.invoiceDiscountPaise,
      required this.taxablePaise,
      required this.cgstPaise,
      required this.sgstPaise,
      required this.igstPaise,
      required this.shippingPaise,
      required this.otherChargesPaise,
      required this.roundOffPaise,
      required this.grandTotalPaise,
      required this.paidPaise,
      required this.balancePaise,
      this.notes,
      this.terms,
      this.validityDate,
      this.referenceInvoiceId,
      this.convertedFromId,
      this.creditDebitReason,
      this.customerSnapshotJson,
      this.businessSnapshotJson,
      this.templateSnapshotJson,
      this.taxSummaryJson,
      this.finalizedAt,
      this.cancelledAt,
      this.cancelReason,
      required this.version,
      required this.localRevision,
      required this.syncStatus,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    if (!nullToAbsent || deviceId != null) {
      map['device_id'] = Variable<String>(deviceId);
    }
    map['invoice_type'] = Variable<String>(invoiceType);
    if (!nullToAbsent || invoiceNumber != null) {
      map['invoice_number'] = Variable<String>(invoiceNumber);
    }
    map['temp_local_number'] = Variable<String>(tempLocalNumber);
    map['financial_year'] = Variable<String>(financialYear);
    map['status'] = Variable<String>(status);
    map['issue_date'] = Variable<DateTime>(issueDate);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<DateTime>(dueDate);
    }
    if (!nullToAbsent || placeOfSupplyState != null) {
      map['place_of_supply_state'] = Variable<String>(placeOfSupplyState);
    }
    map['is_inter_state'] = Variable<bool>(isInterState);
    map['is_reverse_charge'] = Variable<bool>(isReverseCharge);
    map['is_tax_inclusive'] = Variable<bool>(isTaxInclusive);
    map['subtotal_paise'] = Variable<int>(subtotalPaise);
    map['item_discount_paise'] = Variable<int>(itemDiscountPaise);
    map['discount_type'] = Variable<String>(discountType);
    map['discount_value'] = Variable<int>(discountValue);
    map['invoice_discount_paise'] = Variable<int>(invoiceDiscountPaise);
    map['taxable_paise'] = Variable<int>(taxablePaise);
    map['cgst_paise'] = Variable<int>(cgstPaise);
    map['sgst_paise'] = Variable<int>(sgstPaise);
    map['igst_paise'] = Variable<int>(igstPaise);
    map['shipping_paise'] = Variable<int>(shippingPaise);
    map['other_charges_paise'] = Variable<int>(otherChargesPaise);
    map['round_off_paise'] = Variable<int>(roundOffPaise);
    map['grand_total_paise'] = Variable<int>(grandTotalPaise);
    map['paid_paise'] = Variable<int>(paidPaise);
    map['balance_paise'] = Variable<int>(balancePaise);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || terms != null) {
      map['terms'] = Variable<String>(terms);
    }
    if (!nullToAbsent || validityDate != null) {
      map['validity_date'] = Variable<DateTime>(validityDate);
    }
    if (!nullToAbsent || referenceInvoiceId != null) {
      map['reference_invoice_id'] = Variable<String>(referenceInvoiceId);
    }
    if (!nullToAbsent || convertedFromId != null) {
      map['converted_from_id'] = Variable<String>(convertedFromId);
    }
    if (!nullToAbsent || creditDebitReason != null) {
      map['credit_debit_reason'] = Variable<String>(creditDebitReason);
    }
    if (!nullToAbsent || customerSnapshotJson != null) {
      map['customer_snapshot_json'] = Variable<String>(customerSnapshotJson);
    }
    if (!nullToAbsent || businessSnapshotJson != null) {
      map['business_snapshot_json'] = Variable<String>(businessSnapshotJson);
    }
    if (!nullToAbsent || templateSnapshotJson != null) {
      map['template_snapshot_json'] = Variable<String>(templateSnapshotJson);
    }
    if (!nullToAbsent || taxSummaryJson != null) {
      map['tax_summary_json'] = Variable<String>(taxSummaryJson);
    }
    if (!nullToAbsent || finalizedAt != null) {
      map['finalized_at'] = Variable<DateTime>(finalizedAt);
    }
    if (!nullToAbsent || cancelledAt != null) {
      map['cancelled_at'] = Variable<DateTime>(cancelledAt);
    }
    if (!nullToAbsent || cancelReason != null) {
      map['cancel_reason'] = Variable<String>(cancelReason);
    }
    map['version'] = Variable<int>(version);
    map['local_revision'] = Variable<int>(localRevision);
    map['sync_status'] = Variable<String>(syncStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  LocalInvoicesCompanion toCompanion(bool nullToAbsent) {
    return LocalInvoicesCompanion(
      id: Value(id),
      businessId: Value(businessId),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      deviceId: deviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceId),
      invoiceType: Value(invoiceType),
      invoiceNumber: invoiceNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(invoiceNumber),
      tempLocalNumber: Value(tempLocalNumber),
      financialYear: Value(financialYear),
      status: Value(status),
      issueDate: Value(issueDate),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      placeOfSupplyState: placeOfSupplyState == null && nullToAbsent
          ? const Value.absent()
          : Value(placeOfSupplyState),
      isInterState: Value(isInterState),
      isReverseCharge: Value(isReverseCharge),
      isTaxInclusive: Value(isTaxInclusive),
      subtotalPaise: Value(subtotalPaise),
      itemDiscountPaise: Value(itemDiscountPaise),
      discountType: Value(discountType),
      discountValue: Value(discountValue),
      invoiceDiscountPaise: Value(invoiceDiscountPaise),
      taxablePaise: Value(taxablePaise),
      cgstPaise: Value(cgstPaise),
      sgstPaise: Value(sgstPaise),
      igstPaise: Value(igstPaise),
      shippingPaise: Value(shippingPaise),
      otherChargesPaise: Value(otherChargesPaise),
      roundOffPaise: Value(roundOffPaise),
      grandTotalPaise: Value(grandTotalPaise),
      paidPaise: Value(paidPaise),
      balancePaise: Value(balancePaise),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      terms:
          terms == null && nullToAbsent ? const Value.absent() : Value(terms),
      validityDate: validityDate == null && nullToAbsent
          ? const Value.absent()
          : Value(validityDate),
      referenceInvoiceId: referenceInvoiceId == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceInvoiceId),
      convertedFromId: convertedFromId == null && nullToAbsent
          ? const Value.absent()
          : Value(convertedFromId),
      creditDebitReason: creditDebitReason == null && nullToAbsent
          ? const Value.absent()
          : Value(creditDebitReason),
      customerSnapshotJson: customerSnapshotJson == null && nullToAbsent
          ? const Value.absent()
          : Value(customerSnapshotJson),
      businessSnapshotJson: businessSnapshotJson == null && nullToAbsent
          ? const Value.absent()
          : Value(businessSnapshotJson),
      templateSnapshotJson: templateSnapshotJson == null && nullToAbsent
          ? const Value.absent()
          : Value(templateSnapshotJson),
      taxSummaryJson: taxSummaryJson == null && nullToAbsent
          ? const Value.absent()
          : Value(taxSummaryJson),
      finalizedAt: finalizedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finalizedAt),
      cancelledAt: cancelledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(cancelledAt),
      cancelReason: cancelReason == null && nullToAbsent
          ? const Value.absent()
          : Value(cancelReason),
      version: Value(version),
      localRevision: Value(localRevision),
      syncStatus: Value(syncStatus),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalInvoice.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalInvoice(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      deviceId: serializer.fromJson<String?>(json['deviceId']),
      invoiceType: serializer.fromJson<String>(json['invoiceType']),
      invoiceNumber: serializer.fromJson<String?>(json['invoiceNumber']),
      tempLocalNumber: serializer.fromJson<String>(json['tempLocalNumber']),
      financialYear: serializer.fromJson<String>(json['financialYear']),
      status: serializer.fromJson<String>(json['status']),
      issueDate: serializer.fromJson<DateTime>(json['issueDate']),
      dueDate: serializer.fromJson<DateTime?>(json['dueDate']),
      placeOfSupplyState:
          serializer.fromJson<String?>(json['placeOfSupplyState']),
      isInterState: serializer.fromJson<bool>(json['isInterState']),
      isReverseCharge: serializer.fromJson<bool>(json['isReverseCharge']),
      isTaxInclusive: serializer.fromJson<bool>(json['isTaxInclusive']),
      subtotalPaise: serializer.fromJson<int>(json['subtotalPaise']),
      itemDiscountPaise: serializer.fromJson<int>(json['itemDiscountPaise']),
      discountType: serializer.fromJson<String>(json['discountType']),
      discountValue: serializer.fromJson<int>(json['discountValue']),
      invoiceDiscountPaise:
          serializer.fromJson<int>(json['invoiceDiscountPaise']),
      taxablePaise: serializer.fromJson<int>(json['taxablePaise']),
      cgstPaise: serializer.fromJson<int>(json['cgstPaise']),
      sgstPaise: serializer.fromJson<int>(json['sgstPaise']),
      igstPaise: serializer.fromJson<int>(json['igstPaise']),
      shippingPaise: serializer.fromJson<int>(json['shippingPaise']),
      otherChargesPaise: serializer.fromJson<int>(json['otherChargesPaise']),
      roundOffPaise: serializer.fromJson<int>(json['roundOffPaise']),
      grandTotalPaise: serializer.fromJson<int>(json['grandTotalPaise']),
      paidPaise: serializer.fromJson<int>(json['paidPaise']),
      balancePaise: serializer.fromJson<int>(json['balancePaise']),
      notes: serializer.fromJson<String?>(json['notes']),
      terms: serializer.fromJson<String?>(json['terms']),
      validityDate: serializer.fromJson<DateTime?>(json['validityDate']),
      referenceInvoiceId:
          serializer.fromJson<String?>(json['referenceInvoiceId']),
      convertedFromId: serializer.fromJson<String?>(json['convertedFromId']),
      creditDebitReason:
          serializer.fromJson<String?>(json['creditDebitReason']),
      customerSnapshotJson:
          serializer.fromJson<String?>(json['customerSnapshotJson']),
      businessSnapshotJson:
          serializer.fromJson<String?>(json['businessSnapshotJson']),
      templateSnapshotJson:
          serializer.fromJson<String?>(json['templateSnapshotJson']),
      taxSummaryJson: serializer.fromJson<String?>(json['taxSummaryJson']),
      finalizedAt: serializer.fromJson<DateTime?>(json['finalizedAt']),
      cancelledAt: serializer.fromJson<DateTime?>(json['cancelledAt']),
      cancelReason: serializer.fromJson<String?>(json['cancelReason']),
      version: serializer.fromJson<int>(json['version']),
      localRevision: serializer.fromJson<int>(json['localRevision']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'customerId': serializer.toJson<String?>(customerId),
      'createdBy': serializer.toJson<String?>(createdBy),
      'deviceId': serializer.toJson<String?>(deviceId),
      'invoiceType': serializer.toJson<String>(invoiceType),
      'invoiceNumber': serializer.toJson<String?>(invoiceNumber),
      'tempLocalNumber': serializer.toJson<String>(tempLocalNumber),
      'financialYear': serializer.toJson<String>(financialYear),
      'status': serializer.toJson<String>(status),
      'issueDate': serializer.toJson<DateTime>(issueDate),
      'dueDate': serializer.toJson<DateTime?>(dueDate),
      'placeOfSupplyState': serializer.toJson<String?>(placeOfSupplyState),
      'isInterState': serializer.toJson<bool>(isInterState),
      'isReverseCharge': serializer.toJson<bool>(isReverseCharge),
      'isTaxInclusive': serializer.toJson<bool>(isTaxInclusive),
      'subtotalPaise': serializer.toJson<int>(subtotalPaise),
      'itemDiscountPaise': serializer.toJson<int>(itemDiscountPaise),
      'discountType': serializer.toJson<String>(discountType),
      'discountValue': serializer.toJson<int>(discountValue),
      'invoiceDiscountPaise': serializer.toJson<int>(invoiceDiscountPaise),
      'taxablePaise': serializer.toJson<int>(taxablePaise),
      'cgstPaise': serializer.toJson<int>(cgstPaise),
      'sgstPaise': serializer.toJson<int>(sgstPaise),
      'igstPaise': serializer.toJson<int>(igstPaise),
      'shippingPaise': serializer.toJson<int>(shippingPaise),
      'otherChargesPaise': serializer.toJson<int>(otherChargesPaise),
      'roundOffPaise': serializer.toJson<int>(roundOffPaise),
      'grandTotalPaise': serializer.toJson<int>(grandTotalPaise),
      'paidPaise': serializer.toJson<int>(paidPaise),
      'balancePaise': serializer.toJson<int>(balancePaise),
      'notes': serializer.toJson<String?>(notes),
      'terms': serializer.toJson<String?>(terms),
      'validityDate': serializer.toJson<DateTime?>(validityDate),
      'referenceInvoiceId': serializer.toJson<String?>(referenceInvoiceId),
      'convertedFromId': serializer.toJson<String?>(convertedFromId),
      'creditDebitReason': serializer.toJson<String?>(creditDebitReason),
      'customerSnapshotJson': serializer.toJson<String?>(customerSnapshotJson),
      'businessSnapshotJson': serializer.toJson<String?>(businessSnapshotJson),
      'templateSnapshotJson': serializer.toJson<String?>(templateSnapshotJson),
      'taxSummaryJson': serializer.toJson<String?>(taxSummaryJson),
      'finalizedAt': serializer.toJson<DateTime?>(finalizedAt),
      'cancelledAt': serializer.toJson<DateTime?>(cancelledAt),
      'cancelReason': serializer.toJson<String?>(cancelReason),
      'version': serializer.toJson<int>(version),
      'localRevision': serializer.toJson<int>(localRevision),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalInvoice copyWith(
          {String? id,
          String? businessId,
          Value<String?> customerId = const Value.absent(),
          Value<String?> createdBy = const Value.absent(),
          Value<String?> deviceId = const Value.absent(),
          String? invoiceType,
          Value<String?> invoiceNumber = const Value.absent(),
          String? tempLocalNumber,
          String? financialYear,
          String? status,
          DateTime? issueDate,
          Value<DateTime?> dueDate = const Value.absent(),
          Value<String?> placeOfSupplyState = const Value.absent(),
          bool? isInterState,
          bool? isReverseCharge,
          bool? isTaxInclusive,
          int? subtotalPaise,
          int? itemDiscountPaise,
          String? discountType,
          int? discountValue,
          int? invoiceDiscountPaise,
          int? taxablePaise,
          int? cgstPaise,
          int? sgstPaise,
          int? igstPaise,
          int? shippingPaise,
          int? otherChargesPaise,
          int? roundOffPaise,
          int? grandTotalPaise,
          int? paidPaise,
          int? balancePaise,
          Value<String?> notes = const Value.absent(),
          Value<String?> terms = const Value.absent(),
          Value<DateTime?> validityDate = const Value.absent(),
          Value<String?> referenceInvoiceId = const Value.absent(),
          Value<String?> convertedFromId = const Value.absent(),
          Value<String?> creditDebitReason = const Value.absent(),
          Value<String?> customerSnapshotJson = const Value.absent(),
          Value<String?> businessSnapshotJson = const Value.absent(),
          Value<String?> templateSnapshotJson = const Value.absent(),
          Value<String?> taxSummaryJson = const Value.absent(),
          Value<DateTime?> finalizedAt = const Value.absent(),
          Value<DateTime?> cancelledAt = const Value.absent(),
          Value<String?> cancelReason = const Value.absent(),
          int? version,
          int? localRevision,
          String? syncStatus,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      LocalInvoice(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        customerId: customerId.present ? customerId.value : this.customerId,
        createdBy: createdBy.present ? createdBy.value : this.createdBy,
        deviceId: deviceId.present ? deviceId.value : this.deviceId,
        invoiceType: invoiceType ?? this.invoiceType,
        invoiceNumber:
            invoiceNumber.present ? invoiceNumber.value : this.invoiceNumber,
        tempLocalNumber: tempLocalNumber ?? this.tempLocalNumber,
        financialYear: financialYear ?? this.financialYear,
        status: status ?? this.status,
        issueDate: issueDate ?? this.issueDate,
        dueDate: dueDate.present ? dueDate.value : this.dueDate,
        placeOfSupplyState: placeOfSupplyState.present
            ? placeOfSupplyState.value
            : this.placeOfSupplyState,
        isInterState: isInterState ?? this.isInterState,
        isReverseCharge: isReverseCharge ?? this.isReverseCharge,
        isTaxInclusive: isTaxInclusive ?? this.isTaxInclusive,
        subtotalPaise: subtotalPaise ?? this.subtotalPaise,
        itemDiscountPaise: itemDiscountPaise ?? this.itemDiscountPaise,
        discountType: discountType ?? this.discountType,
        discountValue: discountValue ?? this.discountValue,
        invoiceDiscountPaise: invoiceDiscountPaise ?? this.invoiceDiscountPaise,
        taxablePaise: taxablePaise ?? this.taxablePaise,
        cgstPaise: cgstPaise ?? this.cgstPaise,
        sgstPaise: sgstPaise ?? this.sgstPaise,
        igstPaise: igstPaise ?? this.igstPaise,
        shippingPaise: shippingPaise ?? this.shippingPaise,
        otherChargesPaise: otherChargesPaise ?? this.otherChargesPaise,
        roundOffPaise: roundOffPaise ?? this.roundOffPaise,
        grandTotalPaise: grandTotalPaise ?? this.grandTotalPaise,
        paidPaise: paidPaise ?? this.paidPaise,
        balancePaise: balancePaise ?? this.balancePaise,
        notes: notes.present ? notes.value : this.notes,
        terms: terms.present ? terms.value : this.terms,
        validityDate:
            validityDate.present ? validityDate.value : this.validityDate,
        referenceInvoiceId: referenceInvoiceId.present
            ? referenceInvoiceId.value
            : this.referenceInvoiceId,
        convertedFromId: convertedFromId.present
            ? convertedFromId.value
            : this.convertedFromId,
        creditDebitReason: creditDebitReason.present
            ? creditDebitReason.value
            : this.creditDebitReason,
        customerSnapshotJson: customerSnapshotJson.present
            ? customerSnapshotJson.value
            : this.customerSnapshotJson,
        businessSnapshotJson: businessSnapshotJson.present
            ? businessSnapshotJson.value
            : this.businessSnapshotJson,
        templateSnapshotJson: templateSnapshotJson.present
            ? templateSnapshotJson.value
            : this.templateSnapshotJson,
        taxSummaryJson:
            taxSummaryJson.present ? taxSummaryJson.value : this.taxSummaryJson,
        finalizedAt: finalizedAt.present ? finalizedAt.value : this.finalizedAt,
        cancelledAt: cancelledAt.present ? cancelledAt.value : this.cancelledAt,
        cancelReason:
            cancelReason.present ? cancelReason.value : this.cancelReason,
        version: version ?? this.version,
        localRevision: localRevision ?? this.localRevision,
        syncStatus: syncStatus ?? this.syncStatus,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  LocalInvoice copyWithCompanion(LocalInvoicesCompanion data) {
    return LocalInvoice(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      customerId:
          data.customerId.present ? data.customerId.value : this.customerId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      invoiceType:
          data.invoiceType.present ? data.invoiceType.value : this.invoiceType,
      invoiceNumber: data.invoiceNumber.present
          ? data.invoiceNumber.value
          : this.invoiceNumber,
      tempLocalNumber: data.tempLocalNumber.present
          ? data.tempLocalNumber.value
          : this.tempLocalNumber,
      financialYear: data.financialYear.present
          ? data.financialYear.value
          : this.financialYear,
      status: data.status.present ? data.status.value : this.status,
      issueDate: data.issueDate.present ? data.issueDate.value : this.issueDate,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      placeOfSupplyState: data.placeOfSupplyState.present
          ? data.placeOfSupplyState.value
          : this.placeOfSupplyState,
      isInterState: data.isInterState.present
          ? data.isInterState.value
          : this.isInterState,
      isReverseCharge: data.isReverseCharge.present
          ? data.isReverseCharge.value
          : this.isReverseCharge,
      isTaxInclusive: data.isTaxInclusive.present
          ? data.isTaxInclusive.value
          : this.isTaxInclusive,
      subtotalPaise: data.subtotalPaise.present
          ? data.subtotalPaise.value
          : this.subtotalPaise,
      itemDiscountPaise: data.itemDiscountPaise.present
          ? data.itemDiscountPaise.value
          : this.itemDiscountPaise,
      discountType: data.discountType.present
          ? data.discountType.value
          : this.discountType,
      discountValue: data.discountValue.present
          ? data.discountValue.value
          : this.discountValue,
      invoiceDiscountPaise: data.invoiceDiscountPaise.present
          ? data.invoiceDiscountPaise.value
          : this.invoiceDiscountPaise,
      taxablePaise: data.taxablePaise.present
          ? data.taxablePaise.value
          : this.taxablePaise,
      cgstPaise: data.cgstPaise.present ? data.cgstPaise.value : this.cgstPaise,
      sgstPaise: data.sgstPaise.present ? data.sgstPaise.value : this.sgstPaise,
      igstPaise: data.igstPaise.present ? data.igstPaise.value : this.igstPaise,
      shippingPaise: data.shippingPaise.present
          ? data.shippingPaise.value
          : this.shippingPaise,
      otherChargesPaise: data.otherChargesPaise.present
          ? data.otherChargesPaise.value
          : this.otherChargesPaise,
      roundOffPaise: data.roundOffPaise.present
          ? data.roundOffPaise.value
          : this.roundOffPaise,
      grandTotalPaise: data.grandTotalPaise.present
          ? data.grandTotalPaise.value
          : this.grandTotalPaise,
      paidPaise: data.paidPaise.present ? data.paidPaise.value : this.paidPaise,
      balancePaise: data.balancePaise.present
          ? data.balancePaise.value
          : this.balancePaise,
      notes: data.notes.present ? data.notes.value : this.notes,
      terms: data.terms.present ? data.terms.value : this.terms,
      validityDate: data.validityDate.present
          ? data.validityDate.value
          : this.validityDate,
      referenceInvoiceId: data.referenceInvoiceId.present
          ? data.referenceInvoiceId.value
          : this.referenceInvoiceId,
      convertedFromId: data.convertedFromId.present
          ? data.convertedFromId.value
          : this.convertedFromId,
      creditDebitReason: data.creditDebitReason.present
          ? data.creditDebitReason.value
          : this.creditDebitReason,
      customerSnapshotJson: data.customerSnapshotJson.present
          ? data.customerSnapshotJson.value
          : this.customerSnapshotJson,
      businessSnapshotJson: data.businessSnapshotJson.present
          ? data.businessSnapshotJson.value
          : this.businessSnapshotJson,
      templateSnapshotJson: data.templateSnapshotJson.present
          ? data.templateSnapshotJson.value
          : this.templateSnapshotJson,
      taxSummaryJson: data.taxSummaryJson.present
          ? data.taxSummaryJson.value
          : this.taxSummaryJson,
      finalizedAt:
          data.finalizedAt.present ? data.finalizedAt.value : this.finalizedAt,
      cancelledAt:
          data.cancelledAt.present ? data.cancelledAt.value : this.cancelledAt,
      cancelReason: data.cancelReason.present
          ? data.cancelReason.value
          : this.cancelReason,
      version: data.version.present ? data.version.value : this.version,
      localRevision: data.localRevision.present
          ? data.localRevision.value
          : this.localRevision,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalInvoice(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('customerId: $customerId, ')
          ..write('createdBy: $createdBy, ')
          ..write('deviceId: $deviceId, ')
          ..write('invoiceType: $invoiceType, ')
          ..write('invoiceNumber: $invoiceNumber, ')
          ..write('tempLocalNumber: $tempLocalNumber, ')
          ..write('financialYear: $financialYear, ')
          ..write('status: $status, ')
          ..write('issueDate: $issueDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('placeOfSupplyState: $placeOfSupplyState, ')
          ..write('isInterState: $isInterState, ')
          ..write('isReverseCharge: $isReverseCharge, ')
          ..write('isTaxInclusive: $isTaxInclusive, ')
          ..write('subtotalPaise: $subtotalPaise, ')
          ..write('itemDiscountPaise: $itemDiscountPaise, ')
          ..write('discountType: $discountType, ')
          ..write('discountValue: $discountValue, ')
          ..write('invoiceDiscountPaise: $invoiceDiscountPaise, ')
          ..write('taxablePaise: $taxablePaise, ')
          ..write('cgstPaise: $cgstPaise, ')
          ..write('sgstPaise: $sgstPaise, ')
          ..write('igstPaise: $igstPaise, ')
          ..write('shippingPaise: $shippingPaise, ')
          ..write('otherChargesPaise: $otherChargesPaise, ')
          ..write('roundOffPaise: $roundOffPaise, ')
          ..write('grandTotalPaise: $grandTotalPaise, ')
          ..write('paidPaise: $paidPaise, ')
          ..write('balancePaise: $balancePaise, ')
          ..write('notes: $notes, ')
          ..write('terms: $terms, ')
          ..write('validityDate: $validityDate, ')
          ..write('referenceInvoiceId: $referenceInvoiceId, ')
          ..write('convertedFromId: $convertedFromId, ')
          ..write('creditDebitReason: $creditDebitReason, ')
          ..write('customerSnapshotJson: $customerSnapshotJson, ')
          ..write('businessSnapshotJson: $businessSnapshotJson, ')
          ..write('templateSnapshotJson: $templateSnapshotJson, ')
          ..write('taxSummaryJson: $taxSummaryJson, ')
          ..write('finalizedAt: $finalizedAt, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('cancelReason: $cancelReason, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        businessId,
        customerId,
        createdBy,
        deviceId,
        invoiceType,
        invoiceNumber,
        tempLocalNumber,
        financialYear,
        status,
        issueDate,
        dueDate,
        placeOfSupplyState,
        isInterState,
        isReverseCharge,
        isTaxInclusive,
        subtotalPaise,
        itemDiscountPaise,
        discountType,
        discountValue,
        invoiceDiscountPaise,
        taxablePaise,
        cgstPaise,
        sgstPaise,
        igstPaise,
        shippingPaise,
        otherChargesPaise,
        roundOffPaise,
        grandTotalPaise,
        paidPaise,
        balancePaise,
        notes,
        terms,
        validityDate,
        referenceInvoiceId,
        convertedFromId,
        creditDebitReason,
        customerSnapshotJson,
        businessSnapshotJson,
        templateSnapshotJson,
        taxSummaryJson,
        finalizedAt,
        cancelledAt,
        cancelReason,
        version,
        localRevision,
        syncStatus,
        createdAt,
        updatedAt,
        deletedAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalInvoice &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.customerId == this.customerId &&
          other.createdBy == this.createdBy &&
          other.deviceId == this.deviceId &&
          other.invoiceType == this.invoiceType &&
          other.invoiceNumber == this.invoiceNumber &&
          other.tempLocalNumber == this.tempLocalNumber &&
          other.financialYear == this.financialYear &&
          other.status == this.status &&
          other.issueDate == this.issueDate &&
          other.dueDate == this.dueDate &&
          other.placeOfSupplyState == this.placeOfSupplyState &&
          other.isInterState == this.isInterState &&
          other.isReverseCharge == this.isReverseCharge &&
          other.isTaxInclusive == this.isTaxInclusive &&
          other.subtotalPaise == this.subtotalPaise &&
          other.itemDiscountPaise == this.itemDiscountPaise &&
          other.discountType == this.discountType &&
          other.discountValue == this.discountValue &&
          other.invoiceDiscountPaise == this.invoiceDiscountPaise &&
          other.taxablePaise == this.taxablePaise &&
          other.cgstPaise == this.cgstPaise &&
          other.sgstPaise == this.sgstPaise &&
          other.igstPaise == this.igstPaise &&
          other.shippingPaise == this.shippingPaise &&
          other.otherChargesPaise == this.otherChargesPaise &&
          other.roundOffPaise == this.roundOffPaise &&
          other.grandTotalPaise == this.grandTotalPaise &&
          other.paidPaise == this.paidPaise &&
          other.balancePaise == this.balancePaise &&
          other.notes == this.notes &&
          other.terms == this.terms &&
          other.validityDate == this.validityDate &&
          other.referenceInvoiceId == this.referenceInvoiceId &&
          other.convertedFromId == this.convertedFromId &&
          other.creditDebitReason == this.creditDebitReason &&
          other.customerSnapshotJson == this.customerSnapshotJson &&
          other.businessSnapshotJson == this.businessSnapshotJson &&
          other.templateSnapshotJson == this.templateSnapshotJson &&
          other.taxSummaryJson == this.taxSummaryJson &&
          other.finalizedAt == this.finalizedAt &&
          other.cancelledAt == this.cancelledAt &&
          other.cancelReason == this.cancelReason &&
          other.version == this.version &&
          other.localRevision == this.localRevision &&
          other.syncStatus == this.syncStatus &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class LocalInvoicesCompanion extends UpdateCompanion<LocalInvoice> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String?> customerId;
  final Value<String?> createdBy;
  final Value<String?> deviceId;
  final Value<String> invoiceType;
  final Value<String?> invoiceNumber;
  final Value<String> tempLocalNumber;
  final Value<String> financialYear;
  final Value<String> status;
  final Value<DateTime> issueDate;
  final Value<DateTime?> dueDate;
  final Value<String?> placeOfSupplyState;
  final Value<bool> isInterState;
  final Value<bool> isReverseCharge;
  final Value<bool> isTaxInclusive;
  final Value<int> subtotalPaise;
  final Value<int> itemDiscountPaise;
  final Value<String> discountType;
  final Value<int> discountValue;
  final Value<int> invoiceDiscountPaise;
  final Value<int> taxablePaise;
  final Value<int> cgstPaise;
  final Value<int> sgstPaise;
  final Value<int> igstPaise;
  final Value<int> shippingPaise;
  final Value<int> otherChargesPaise;
  final Value<int> roundOffPaise;
  final Value<int> grandTotalPaise;
  final Value<int> paidPaise;
  final Value<int> balancePaise;
  final Value<String?> notes;
  final Value<String?> terms;
  final Value<DateTime?> validityDate;
  final Value<String?> referenceInvoiceId;
  final Value<String?> convertedFromId;
  final Value<String?> creditDebitReason;
  final Value<String?> customerSnapshotJson;
  final Value<String?> businessSnapshotJson;
  final Value<String?> templateSnapshotJson;
  final Value<String?> taxSummaryJson;
  final Value<DateTime?> finalizedAt;
  final Value<DateTime?> cancelledAt;
  final Value<String?> cancelReason;
  final Value<int> version;
  final Value<int> localRevision;
  final Value<String> syncStatus;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const LocalInvoicesCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.invoiceType = const Value.absent(),
    this.invoiceNumber = const Value.absent(),
    this.tempLocalNumber = const Value.absent(),
    this.financialYear = const Value.absent(),
    this.status = const Value.absent(),
    this.issueDate = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.placeOfSupplyState = const Value.absent(),
    this.isInterState = const Value.absent(),
    this.isReverseCharge = const Value.absent(),
    this.isTaxInclusive = const Value.absent(),
    this.subtotalPaise = const Value.absent(),
    this.itemDiscountPaise = const Value.absent(),
    this.discountType = const Value.absent(),
    this.discountValue = const Value.absent(),
    this.invoiceDiscountPaise = const Value.absent(),
    this.taxablePaise = const Value.absent(),
    this.cgstPaise = const Value.absent(),
    this.sgstPaise = const Value.absent(),
    this.igstPaise = const Value.absent(),
    this.shippingPaise = const Value.absent(),
    this.otherChargesPaise = const Value.absent(),
    this.roundOffPaise = const Value.absent(),
    this.grandTotalPaise = const Value.absent(),
    this.paidPaise = const Value.absent(),
    this.balancePaise = const Value.absent(),
    this.notes = const Value.absent(),
    this.terms = const Value.absent(),
    this.validityDate = const Value.absent(),
    this.referenceInvoiceId = const Value.absent(),
    this.convertedFromId = const Value.absent(),
    this.creditDebitReason = const Value.absent(),
    this.customerSnapshotJson = const Value.absent(),
    this.businessSnapshotJson = const Value.absent(),
    this.templateSnapshotJson = const Value.absent(),
    this.taxSummaryJson = const Value.absent(),
    this.finalizedAt = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.cancelReason = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalInvoicesCompanion.insert({
    required String id,
    required String businessId,
    this.customerId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.invoiceType = const Value.absent(),
    this.invoiceNumber = const Value.absent(),
    required String tempLocalNumber,
    this.financialYear = const Value.absent(),
    this.status = const Value.absent(),
    this.issueDate = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.placeOfSupplyState = const Value.absent(),
    this.isInterState = const Value.absent(),
    this.isReverseCharge = const Value.absent(),
    this.isTaxInclusive = const Value.absent(),
    this.subtotalPaise = const Value.absent(),
    this.itemDiscountPaise = const Value.absent(),
    this.discountType = const Value.absent(),
    this.discountValue = const Value.absent(),
    this.invoiceDiscountPaise = const Value.absent(),
    this.taxablePaise = const Value.absent(),
    this.cgstPaise = const Value.absent(),
    this.sgstPaise = const Value.absent(),
    this.igstPaise = const Value.absent(),
    this.shippingPaise = const Value.absent(),
    this.otherChargesPaise = const Value.absent(),
    this.roundOffPaise = const Value.absent(),
    this.grandTotalPaise = const Value.absent(),
    this.paidPaise = const Value.absent(),
    this.balancePaise = const Value.absent(),
    this.notes = const Value.absent(),
    this.terms = const Value.absent(),
    this.validityDate = const Value.absent(),
    this.referenceInvoiceId = const Value.absent(),
    this.convertedFromId = const Value.absent(),
    this.creditDebitReason = const Value.absent(),
    this.customerSnapshotJson = const Value.absent(),
    this.businessSnapshotJson = const Value.absent(),
    this.templateSnapshotJson = const Value.absent(),
    this.taxSummaryJson = const Value.absent(),
    this.finalizedAt = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.cancelReason = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        tempLocalNumber = Value(tempLocalNumber);
  static Insertable<LocalInvoice> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? customerId,
    Expression<String>? createdBy,
    Expression<String>? deviceId,
    Expression<String>? invoiceType,
    Expression<String>? invoiceNumber,
    Expression<String>? tempLocalNumber,
    Expression<String>? financialYear,
    Expression<String>? status,
    Expression<DateTime>? issueDate,
    Expression<DateTime>? dueDate,
    Expression<String>? placeOfSupplyState,
    Expression<bool>? isInterState,
    Expression<bool>? isReverseCharge,
    Expression<bool>? isTaxInclusive,
    Expression<int>? subtotalPaise,
    Expression<int>? itemDiscountPaise,
    Expression<String>? discountType,
    Expression<int>? discountValue,
    Expression<int>? invoiceDiscountPaise,
    Expression<int>? taxablePaise,
    Expression<int>? cgstPaise,
    Expression<int>? sgstPaise,
    Expression<int>? igstPaise,
    Expression<int>? shippingPaise,
    Expression<int>? otherChargesPaise,
    Expression<int>? roundOffPaise,
    Expression<int>? grandTotalPaise,
    Expression<int>? paidPaise,
    Expression<int>? balancePaise,
    Expression<String>? notes,
    Expression<String>? terms,
    Expression<DateTime>? validityDate,
    Expression<String>? referenceInvoiceId,
    Expression<String>? convertedFromId,
    Expression<String>? creditDebitReason,
    Expression<String>? customerSnapshotJson,
    Expression<String>? businessSnapshotJson,
    Expression<String>? templateSnapshotJson,
    Expression<String>? taxSummaryJson,
    Expression<DateTime>? finalizedAt,
    Expression<DateTime>? cancelledAt,
    Expression<String>? cancelReason,
    Expression<int>? version,
    Expression<int>? localRevision,
    Expression<String>? syncStatus,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (customerId != null) 'customer_id': customerId,
      if (createdBy != null) 'created_by': createdBy,
      if (deviceId != null) 'device_id': deviceId,
      if (invoiceType != null) 'invoice_type': invoiceType,
      if (invoiceNumber != null) 'invoice_number': invoiceNumber,
      if (tempLocalNumber != null) 'temp_local_number': tempLocalNumber,
      if (financialYear != null) 'financial_year': financialYear,
      if (status != null) 'status': status,
      if (issueDate != null) 'issue_date': issueDate,
      if (dueDate != null) 'due_date': dueDate,
      if (placeOfSupplyState != null)
        'place_of_supply_state': placeOfSupplyState,
      if (isInterState != null) 'is_inter_state': isInterState,
      if (isReverseCharge != null) 'is_reverse_charge': isReverseCharge,
      if (isTaxInclusive != null) 'is_tax_inclusive': isTaxInclusive,
      if (subtotalPaise != null) 'subtotal_paise': subtotalPaise,
      if (itemDiscountPaise != null) 'item_discount_paise': itemDiscountPaise,
      if (discountType != null) 'discount_type': discountType,
      if (discountValue != null) 'discount_value': discountValue,
      if (invoiceDiscountPaise != null)
        'invoice_discount_paise': invoiceDiscountPaise,
      if (taxablePaise != null) 'taxable_paise': taxablePaise,
      if (cgstPaise != null) 'cgst_paise': cgstPaise,
      if (sgstPaise != null) 'sgst_paise': sgstPaise,
      if (igstPaise != null) 'igst_paise': igstPaise,
      if (shippingPaise != null) 'shipping_paise': shippingPaise,
      if (otherChargesPaise != null) 'other_charges_paise': otherChargesPaise,
      if (roundOffPaise != null) 'round_off_paise': roundOffPaise,
      if (grandTotalPaise != null) 'grand_total_paise': grandTotalPaise,
      if (paidPaise != null) 'paid_paise': paidPaise,
      if (balancePaise != null) 'balance_paise': balancePaise,
      if (notes != null) 'notes': notes,
      if (terms != null) 'terms': terms,
      if (validityDate != null) 'validity_date': validityDate,
      if (referenceInvoiceId != null)
        'reference_invoice_id': referenceInvoiceId,
      if (convertedFromId != null) 'converted_from_id': convertedFromId,
      if (creditDebitReason != null) 'credit_debit_reason': creditDebitReason,
      if (customerSnapshotJson != null)
        'customer_snapshot_json': customerSnapshotJson,
      if (businessSnapshotJson != null)
        'business_snapshot_json': businessSnapshotJson,
      if (templateSnapshotJson != null)
        'template_snapshot_json': templateSnapshotJson,
      if (taxSummaryJson != null) 'tax_summary_json': taxSummaryJson,
      if (finalizedAt != null) 'finalized_at': finalizedAt,
      if (cancelledAt != null) 'cancelled_at': cancelledAt,
      if (cancelReason != null) 'cancel_reason': cancelReason,
      if (version != null) 'version': version,
      if (localRevision != null) 'local_revision': localRevision,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalInvoicesCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String?>? customerId,
      Value<String?>? createdBy,
      Value<String?>? deviceId,
      Value<String>? invoiceType,
      Value<String?>? invoiceNumber,
      Value<String>? tempLocalNumber,
      Value<String>? financialYear,
      Value<String>? status,
      Value<DateTime>? issueDate,
      Value<DateTime?>? dueDate,
      Value<String?>? placeOfSupplyState,
      Value<bool>? isInterState,
      Value<bool>? isReverseCharge,
      Value<bool>? isTaxInclusive,
      Value<int>? subtotalPaise,
      Value<int>? itemDiscountPaise,
      Value<String>? discountType,
      Value<int>? discountValue,
      Value<int>? invoiceDiscountPaise,
      Value<int>? taxablePaise,
      Value<int>? cgstPaise,
      Value<int>? sgstPaise,
      Value<int>? igstPaise,
      Value<int>? shippingPaise,
      Value<int>? otherChargesPaise,
      Value<int>? roundOffPaise,
      Value<int>? grandTotalPaise,
      Value<int>? paidPaise,
      Value<int>? balancePaise,
      Value<String?>? notes,
      Value<String?>? terms,
      Value<DateTime?>? validityDate,
      Value<String?>? referenceInvoiceId,
      Value<String?>? convertedFromId,
      Value<String?>? creditDebitReason,
      Value<String?>? customerSnapshotJson,
      Value<String?>? businessSnapshotJson,
      Value<String?>? templateSnapshotJson,
      Value<String?>? taxSummaryJson,
      Value<DateTime?>? finalizedAt,
      Value<DateTime?>? cancelledAt,
      Value<String?>? cancelReason,
      Value<int>? version,
      Value<int>? localRevision,
      Value<String>? syncStatus,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return LocalInvoicesCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      customerId: customerId ?? this.customerId,
      createdBy: createdBy ?? this.createdBy,
      deviceId: deviceId ?? this.deviceId,
      invoiceType: invoiceType ?? this.invoiceType,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      tempLocalNumber: tempLocalNumber ?? this.tempLocalNumber,
      financialYear: financialYear ?? this.financialYear,
      status: status ?? this.status,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      placeOfSupplyState: placeOfSupplyState ?? this.placeOfSupplyState,
      isInterState: isInterState ?? this.isInterState,
      isReverseCharge: isReverseCharge ?? this.isReverseCharge,
      isTaxInclusive: isTaxInclusive ?? this.isTaxInclusive,
      subtotalPaise: subtotalPaise ?? this.subtotalPaise,
      itemDiscountPaise: itemDiscountPaise ?? this.itemDiscountPaise,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
      invoiceDiscountPaise: invoiceDiscountPaise ?? this.invoiceDiscountPaise,
      taxablePaise: taxablePaise ?? this.taxablePaise,
      cgstPaise: cgstPaise ?? this.cgstPaise,
      sgstPaise: sgstPaise ?? this.sgstPaise,
      igstPaise: igstPaise ?? this.igstPaise,
      shippingPaise: shippingPaise ?? this.shippingPaise,
      otherChargesPaise: otherChargesPaise ?? this.otherChargesPaise,
      roundOffPaise: roundOffPaise ?? this.roundOffPaise,
      grandTotalPaise: grandTotalPaise ?? this.grandTotalPaise,
      paidPaise: paidPaise ?? this.paidPaise,
      balancePaise: balancePaise ?? this.balancePaise,
      notes: notes ?? this.notes,
      terms: terms ?? this.terms,
      validityDate: validityDate ?? this.validityDate,
      referenceInvoiceId: referenceInvoiceId ?? this.referenceInvoiceId,
      convertedFromId: convertedFromId ?? this.convertedFromId,
      creditDebitReason: creditDebitReason ?? this.creditDebitReason,
      customerSnapshotJson: customerSnapshotJson ?? this.customerSnapshotJson,
      businessSnapshotJson: businessSnapshotJson ?? this.businessSnapshotJson,
      templateSnapshotJson: templateSnapshotJson ?? this.templateSnapshotJson,
      taxSummaryJson: taxSummaryJson ?? this.taxSummaryJson,
      finalizedAt: finalizedAt ?? this.finalizedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      cancelReason: cancelReason ?? this.cancelReason,
      version: version ?? this.version,
      localRevision: localRevision ?? this.localRevision,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (invoiceType.present) {
      map['invoice_type'] = Variable<String>(invoiceType.value);
    }
    if (invoiceNumber.present) {
      map['invoice_number'] = Variable<String>(invoiceNumber.value);
    }
    if (tempLocalNumber.present) {
      map['temp_local_number'] = Variable<String>(tempLocalNumber.value);
    }
    if (financialYear.present) {
      map['financial_year'] = Variable<String>(financialYear.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (issueDate.present) {
      map['issue_date'] = Variable<DateTime>(issueDate.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (placeOfSupplyState.present) {
      map['place_of_supply_state'] = Variable<String>(placeOfSupplyState.value);
    }
    if (isInterState.present) {
      map['is_inter_state'] = Variable<bool>(isInterState.value);
    }
    if (isReverseCharge.present) {
      map['is_reverse_charge'] = Variable<bool>(isReverseCharge.value);
    }
    if (isTaxInclusive.present) {
      map['is_tax_inclusive'] = Variable<bool>(isTaxInclusive.value);
    }
    if (subtotalPaise.present) {
      map['subtotal_paise'] = Variable<int>(subtotalPaise.value);
    }
    if (itemDiscountPaise.present) {
      map['item_discount_paise'] = Variable<int>(itemDiscountPaise.value);
    }
    if (discountType.present) {
      map['discount_type'] = Variable<String>(discountType.value);
    }
    if (discountValue.present) {
      map['discount_value'] = Variable<int>(discountValue.value);
    }
    if (invoiceDiscountPaise.present) {
      map['invoice_discount_paise'] = Variable<int>(invoiceDiscountPaise.value);
    }
    if (taxablePaise.present) {
      map['taxable_paise'] = Variable<int>(taxablePaise.value);
    }
    if (cgstPaise.present) {
      map['cgst_paise'] = Variable<int>(cgstPaise.value);
    }
    if (sgstPaise.present) {
      map['sgst_paise'] = Variable<int>(sgstPaise.value);
    }
    if (igstPaise.present) {
      map['igst_paise'] = Variable<int>(igstPaise.value);
    }
    if (shippingPaise.present) {
      map['shipping_paise'] = Variable<int>(shippingPaise.value);
    }
    if (otherChargesPaise.present) {
      map['other_charges_paise'] = Variable<int>(otherChargesPaise.value);
    }
    if (roundOffPaise.present) {
      map['round_off_paise'] = Variable<int>(roundOffPaise.value);
    }
    if (grandTotalPaise.present) {
      map['grand_total_paise'] = Variable<int>(grandTotalPaise.value);
    }
    if (paidPaise.present) {
      map['paid_paise'] = Variable<int>(paidPaise.value);
    }
    if (balancePaise.present) {
      map['balance_paise'] = Variable<int>(balancePaise.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (terms.present) {
      map['terms'] = Variable<String>(terms.value);
    }
    if (validityDate.present) {
      map['validity_date'] = Variable<DateTime>(validityDate.value);
    }
    if (referenceInvoiceId.present) {
      map['reference_invoice_id'] = Variable<String>(referenceInvoiceId.value);
    }
    if (convertedFromId.present) {
      map['converted_from_id'] = Variable<String>(convertedFromId.value);
    }
    if (creditDebitReason.present) {
      map['credit_debit_reason'] = Variable<String>(creditDebitReason.value);
    }
    if (customerSnapshotJson.present) {
      map['customer_snapshot_json'] =
          Variable<String>(customerSnapshotJson.value);
    }
    if (businessSnapshotJson.present) {
      map['business_snapshot_json'] =
          Variable<String>(businessSnapshotJson.value);
    }
    if (templateSnapshotJson.present) {
      map['template_snapshot_json'] =
          Variable<String>(templateSnapshotJson.value);
    }
    if (taxSummaryJson.present) {
      map['tax_summary_json'] = Variable<String>(taxSummaryJson.value);
    }
    if (finalizedAt.present) {
      map['finalized_at'] = Variable<DateTime>(finalizedAt.value);
    }
    if (cancelledAt.present) {
      map['cancelled_at'] = Variable<DateTime>(cancelledAt.value);
    }
    if (cancelReason.present) {
      map['cancel_reason'] = Variable<String>(cancelReason.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (localRevision.present) {
      map['local_revision'] = Variable<int>(localRevision.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalInvoicesCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('customerId: $customerId, ')
          ..write('createdBy: $createdBy, ')
          ..write('deviceId: $deviceId, ')
          ..write('invoiceType: $invoiceType, ')
          ..write('invoiceNumber: $invoiceNumber, ')
          ..write('tempLocalNumber: $tempLocalNumber, ')
          ..write('financialYear: $financialYear, ')
          ..write('status: $status, ')
          ..write('issueDate: $issueDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('placeOfSupplyState: $placeOfSupplyState, ')
          ..write('isInterState: $isInterState, ')
          ..write('isReverseCharge: $isReverseCharge, ')
          ..write('isTaxInclusive: $isTaxInclusive, ')
          ..write('subtotalPaise: $subtotalPaise, ')
          ..write('itemDiscountPaise: $itemDiscountPaise, ')
          ..write('discountType: $discountType, ')
          ..write('discountValue: $discountValue, ')
          ..write('invoiceDiscountPaise: $invoiceDiscountPaise, ')
          ..write('taxablePaise: $taxablePaise, ')
          ..write('cgstPaise: $cgstPaise, ')
          ..write('sgstPaise: $sgstPaise, ')
          ..write('igstPaise: $igstPaise, ')
          ..write('shippingPaise: $shippingPaise, ')
          ..write('otherChargesPaise: $otherChargesPaise, ')
          ..write('roundOffPaise: $roundOffPaise, ')
          ..write('grandTotalPaise: $grandTotalPaise, ')
          ..write('paidPaise: $paidPaise, ')
          ..write('balancePaise: $balancePaise, ')
          ..write('notes: $notes, ')
          ..write('terms: $terms, ')
          ..write('validityDate: $validityDate, ')
          ..write('referenceInvoiceId: $referenceInvoiceId, ')
          ..write('convertedFromId: $convertedFromId, ')
          ..write('creditDebitReason: $creditDebitReason, ')
          ..write('customerSnapshotJson: $customerSnapshotJson, ')
          ..write('businessSnapshotJson: $businessSnapshotJson, ')
          ..write('templateSnapshotJson: $templateSnapshotJson, ')
          ..write('taxSummaryJson: $taxSummaryJson, ')
          ..write('finalizedAt: $finalizedAt, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('cancelReason: $cancelReason, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalInvoiceItemsTable extends LocalInvoiceItems
    with TableInfo<$LocalInvoiceItemsTable, LocalInvoiceItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalInvoiceItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _invoiceIdMeta =
      const VerificationMeta('invoiceId');
  @override
  late final GeneratedColumn<String> invoiceId = GeneratedColumn<String>(
      'invoice_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES local_invoices (id) ON DELETE CASCADE'));
  static const VerificationMeta _productIdMeta =
      const VerificationMeta('productId');
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
      'product_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lineOrderMeta =
      const VerificationMeta('lineOrder');
  @override
  late final GeneratedColumn<int> lineOrder = GeneratedColumn<int>(
      'line_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _itemNameMeta =
      const VerificationMeta('itemName');
  @override
  late final GeneratedColumn<String> itemName = GeneratedColumn<String>(
      'item_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _skuMeta = const VerificationMeta('sku');
  @override
  late final GeneratedColumn<String> sku = GeneratedColumn<String>(
      'sku', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _hsnSacMeta = const VerificationMeta('hsnSac');
  @override
  late final GeneratedColumn<String> hsnSac = GeneratedColumn<String>(
      'hsn_sac', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _unitCodeMeta =
      const VerificationMeta('unitCode');
  @override
  late final GeneratedColumn<String> unitCode = GeneratedColumn<String>(
      'unit_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
      'quantity', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(1.0));
  static const VerificationMeta _unitPricePaiseMeta =
      const VerificationMeta('unitPricePaise');
  @override
  late final GeneratedColumn<int> unitPricePaise = GeneratedColumn<int>(
      'unit_price_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _discountTypeMeta =
      const VerificationMeta('discountType');
  @override
  late final GeneratedColumn<String> discountType = GeneratedColumn<String>(
      'discount_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('AMOUNT'));
  static const VerificationMeta _discountValueMeta =
      const VerificationMeta('discountValue');
  @override
  late final GeneratedColumn<int> discountValue = GeneratedColumn<int>(
      'discount_value', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _discountPaiseMeta =
      const VerificationMeta('discountPaise');
  @override
  late final GeneratedColumn<int> discountPaise = GeneratedColumn<int>(
      'discount_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isTaxInclusiveMeta =
      const VerificationMeta('isTaxInclusive');
  @override
  late final GeneratedColumn<bool> isTaxInclusive = GeneratedColumn<bool>(
      'is_tax_inclusive', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_tax_inclusive" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isExemptMeta =
      const VerificationMeta('isExempt');
  @override
  late final GeneratedColumn<bool> isExempt = GeneratedColumn<bool>(
      'is_exempt', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_exempt" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _gstRateBpsMeta =
      const VerificationMeta('gstRateBps');
  @override
  late final GeneratedColumn<int> gstRateBps = GeneratedColumn<int>(
      'gst_rate_bps', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _taxablePaiseMeta =
      const VerificationMeta('taxablePaise');
  @override
  late final GeneratedColumn<int> taxablePaise = GeneratedColumn<int>(
      'taxable_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _cgstPaiseMeta =
      const VerificationMeta('cgstPaise');
  @override
  late final GeneratedColumn<int> cgstPaise = GeneratedColumn<int>(
      'cgst_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _sgstPaiseMeta =
      const VerificationMeta('sgstPaise');
  @override
  late final GeneratedColumn<int> sgstPaise = GeneratedColumn<int>(
      'sgst_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _igstPaiseMeta =
      const VerificationMeta('igstPaise');
  @override
  late final GeneratedColumn<int> igstPaise = GeneratedColumn<int>(
      'igst_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lineTotalPaiseMeta =
      const VerificationMeta('lineTotalPaise');
  @override
  late final GeneratedColumn<int> lineTotalPaise = GeneratedColumn<int>(
      'line_total_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isCustomItemMeta =
      const VerificationMeta('isCustomItem');
  @override
  late final GeneratedColumn<bool> isCustomItem = GeneratedColumn<bool>(
      'is_custom_item', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_custom_item" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _localRevisionMeta =
      const VerificationMeta('localRevision');
  @override
  late final GeneratedColumn<int> localRevision = GeneratedColumn<int>(
      'local_revision', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDING'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        invoiceId,
        productId,
        lineOrder,
        itemName,
        description,
        sku,
        hsnSac,
        unitCode,
        quantity,
        unitPricePaise,
        discountType,
        discountValue,
        discountPaise,
        isTaxInclusive,
        isExempt,
        gstRateBps,
        taxablePaise,
        cgstPaise,
        sgstPaise,
        igstPaise,
        lineTotalPaise,
        isCustomItem,
        version,
        localRevision,
        syncStatus,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_invoice_items';
  @override
  VerificationContext validateIntegrity(Insertable<LocalInvoiceItem> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('invoice_id')) {
      context.handle(_invoiceIdMeta,
          invoiceId.isAcceptableOrUnknown(data['invoice_id']!, _invoiceIdMeta));
    } else if (isInserting) {
      context.missing(_invoiceIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(_productIdMeta,
          productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta));
    }
    if (data.containsKey('line_order')) {
      context.handle(_lineOrderMeta,
          lineOrder.isAcceptableOrUnknown(data['line_order']!, _lineOrderMeta));
    }
    if (data.containsKey('item_name')) {
      context.handle(_itemNameMeta,
          itemName.isAcceptableOrUnknown(data['item_name']!, _itemNameMeta));
    } else if (isInserting) {
      context.missing(_itemNameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('sku')) {
      context.handle(
          _skuMeta, sku.isAcceptableOrUnknown(data['sku']!, _skuMeta));
    }
    if (data.containsKey('hsn_sac')) {
      context.handle(_hsnSacMeta,
          hsnSac.isAcceptableOrUnknown(data['hsn_sac']!, _hsnSacMeta));
    }
    if (data.containsKey('unit_code')) {
      context.handle(_unitCodeMeta,
          unitCode.isAcceptableOrUnknown(data['unit_code']!, _unitCodeMeta));
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    }
    if (data.containsKey('unit_price_paise')) {
      context.handle(
          _unitPricePaiseMeta,
          unitPricePaise.isAcceptableOrUnknown(
              data['unit_price_paise']!, _unitPricePaiseMeta));
    }
    if (data.containsKey('discount_type')) {
      context.handle(
          _discountTypeMeta,
          discountType.isAcceptableOrUnknown(
              data['discount_type']!, _discountTypeMeta));
    }
    if (data.containsKey('discount_value')) {
      context.handle(
          _discountValueMeta,
          discountValue.isAcceptableOrUnknown(
              data['discount_value']!, _discountValueMeta));
    }
    if (data.containsKey('discount_paise')) {
      context.handle(
          _discountPaiseMeta,
          discountPaise.isAcceptableOrUnknown(
              data['discount_paise']!, _discountPaiseMeta));
    }
    if (data.containsKey('is_tax_inclusive')) {
      context.handle(
          _isTaxInclusiveMeta,
          isTaxInclusive.isAcceptableOrUnknown(
              data['is_tax_inclusive']!, _isTaxInclusiveMeta));
    }
    if (data.containsKey('is_exempt')) {
      context.handle(_isExemptMeta,
          isExempt.isAcceptableOrUnknown(data['is_exempt']!, _isExemptMeta));
    }
    if (data.containsKey('gst_rate_bps')) {
      context.handle(
          _gstRateBpsMeta,
          gstRateBps.isAcceptableOrUnknown(
              data['gst_rate_bps']!, _gstRateBpsMeta));
    }
    if (data.containsKey('taxable_paise')) {
      context.handle(
          _taxablePaiseMeta,
          taxablePaise.isAcceptableOrUnknown(
              data['taxable_paise']!, _taxablePaiseMeta));
    }
    if (data.containsKey('cgst_paise')) {
      context.handle(_cgstPaiseMeta,
          cgstPaise.isAcceptableOrUnknown(data['cgst_paise']!, _cgstPaiseMeta));
    }
    if (data.containsKey('sgst_paise')) {
      context.handle(_sgstPaiseMeta,
          sgstPaise.isAcceptableOrUnknown(data['sgst_paise']!, _sgstPaiseMeta));
    }
    if (data.containsKey('igst_paise')) {
      context.handle(_igstPaiseMeta,
          igstPaise.isAcceptableOrUnknown(data['igst_paise']!, _igstPaiseMeta));
    }
    if (data.containsKey('line_total_paise')) {
      context.handle(
          _lineTotalPaiseMeta,
          lineTotalPaise.isAcceptableOrUnknown(
              data['line_total_paise']!, _lineTotalPaiseMeta));
    }
    if (data.containsKey('is_custom_item')) {
      context.handle(
          _isCustomItemMeta,
          isCustomItem.isAcceptableOrUnknown(
              data['is_custom_item']!, _isCustomItemMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('local_revision')) {
      context.handle(
          _localRevisionMeta,
          localRevision.isAcceptableOrUnknown(
              data['local_revision']!, _localRevisionMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalInvoiceItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalInvoiceItem(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      invoiceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}invoice_id'])!,
      productId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}product_id']),
      lineOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}line_order'])!,
      itemName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}item_name'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description']),
      sku: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sku']),
      hsnSac: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}hsn_sac']),
      unitCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unit_code']),
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}quantity'])!,
      unitPricePaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}unit_price_paise'])!,
      discountType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}discount_type'])!,
      discountValue: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}discount_value'])!,
      discountPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}discount_paise'])!,
      isTaxInclusive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_tax_inclusive'])!,
      isExempt: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_exempt'])!,
      gstRateBps: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}gst_rate_bps'])!,
      taxablePaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}taxable_paise'])!,
      cgstPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cgst_paise'])!,
      sgstPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sgst_paise'])!,
      igstPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}igst_paise'])!,
      lineTotalPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}line_total_paise'])!,
      isCustomItem: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_custom_item'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      localRevision: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}local_revision'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $LocalInvoiceItemsTable createAlias(String alias) {
    return $LocalInvoiceItemsTable(attachedDatabase, alias);
  }
}

class LocalInvoiceItem extends DataClass
    implements Insertable<LocalInvoiceItem> {
  final String id;
  final String businessId;
  final String invoiceId;
  final String? productId;
  final int lineOrder;
  final String itemName;
  final String? description;
  final String? sku;
  final String? hsnSac;
  final String? unitCode;
  final double quantity;
  final int unitPricePaise;
  final String discountType;
  final int discountValue;
  final int discountPaise;
  final bool isTaxInclusive;
  final bool isExempt;
  final int gstRateBps;
  final int taxablePaise;
  final int cgstPaise;
  final int sgstPaise;
  final int igstPaise;
  final int lineTotalPaise;
  final bool isCustomItem;
  final int version;
  final int localRevision;
  final String syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const LocalInvoiceItem(
      {required this.id,
      required this.businessId,
      required this.invoiceId,
      this.productId,
      required this.lineOrder,
      required this.itemName,
      this.description,
      this.sku,
      this.hsnSac,
      this.unitCode,
      required this.quantity,
      required this.unitPricePaise,
      required this.discountType,
      required this.discountValue,
      required this.discountPaise,
      required this.isTaxInclusive,
      required this.isExempt,
      required this.gstRateBps,
      required this.taxablePaise,
      required this.cgstPaise,
      required this.sgstPaise,
      required this.igstPaise,
      required this.lineTotalPaise,
      required this.isCustomItem,
      required this.version,
      required this.localRevision,
      required this.syncStatus,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['invoice_id'] = Variable<String>(invoiceId);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<String>(productId);
    }
    map['line_order'] = Variable<int>(lineOrder);
    map['item_name'] = Variable<String>(itemName);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || sku != null) {
      map['sku'] = Variable<String>(sku);
    }
    if (!nullToAbsent || hsnSac != null) {
      map['hsn_sac'] = Variable<String>(hsnSac);
    }
    if (!nullToAbsent || unitCode != null) {
      map['unit_code'] = Variable<String>(unitCode);
    }
    map['quantity'] = Variable<double>(quantity);
    map['unit_price_paise'] = Variable<int>(unitPricePaise);
    map['discount_type'] = Variable<String>(discountType);
    map['discount_value'] = Variable<int>(discountValue);
    map['discount_paise'] = Variable<int>(discountPaise);
    map['is_tax_inclusive'] = Variable<bool>(isTaxInclusive);
    map['is_exempt'] = Variable<bool>(isExempt);
    map['gst_rate_bps'] = Variable<int>(gstRateBps);
    map['taxable_paise'] = Variable<int>(taxablePaise);
    map['cgst_paise'] = Variable<int>(cgstPaise);
    map['sgst_paise'] = Variable<int>(sgstPaise);
    map['igst_paise'] = Variable<int>(igstPaise);
    map['line_total_paise'] = Variable<int>(lineTotalPaise);
    map['is_custom_item'] = Variable<bool>(isCustomItem);
    map['version'] = Variable<int>(version);
    map['local_revision'] = Variable<int>(localRevision);
    map['sync_status'] = Variable<String>(syncStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  LocalInvoiceItemsCompanion toCompanion(bool nullToAbsent) {
    return LocalInvoiceItemsCompanion(
      id: Value(id),
      businessId: Value(businessId),
      invoiceId: Value(invoiceId),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      lineOrder: Value(lineOrder),
      itemName: Value(itemName),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      sku: sku == null && nullToAbsent ? const Value.absent() : Value(sku),
      hsnSac:
          hsnSac == null && nullToAbsent ? const Value.absent() : Value(hsnSac),
      unitCode: unitCode == null && nullToAbsent
          ? const Value.absent()
          : Value(unitCode),
      quantity: Value(quantity),
      unitPricePaise: Value(unitPricePaise),
      discountType: Value(discountType),
      discountValue: Value(discountValue),
      discountPaise: Value(discountPaise),
      isTaxInclusive: Value(isTaxInclusive),
      isExempt: Value(isExempt),
      gstRateBps: Value(gstRateBps),
      taxablePaise: Value(taxablePaise),
      cgstPaise: Value(cgstPaise),
      sgstPaise: Value(sgstPaise),
      igstPaise: Value(igstPaise),
      lineTotalPaise: Value(lineTotalPaise),
      isCustomItem: Value(isCustomItem),
      version: Value(version),
      localRevision: Value(localRevision),
      syncStatus: Value(syncStatus),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalInvoiceItem.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalInvoiceItem(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      invoiceId: serializer.fromJson<String>(json['invoiceId']),
      productId: serializer.fromJson<String?>(json['productId']),
      lineOrder: serializer.fromJson<int>(json['lineOrder']),
      itemName: serializer.fromJson<String>(json['itemName']),
      description: serializer.fromJson<String?>(json['description']),
      sku: serializer.fromJson<String?>(json['sku']),
      hsnSac: serializer.fromJson<String?>(json['hsnSac']),
      unitCode: serializer.fromJson<String?>(json['unitCode']),
      quantity: serializer.fromJson<double>(json['quantity']),
      unitPricePaise: serializer.fromJson<int>(json['unitPricePaise']),
      discountType: serializer.fromJson<String>(json['discountType']),
      discountValue: serializer.fromJson<int>(json['discountValue']),
      discountPaise: serializer.fromJson<int>(json['discountPaise']),
      isTaxInclusive: serializer.fromJson<bool>(json['isTaxInclusive']),
      isExempt: serializer.fromJson<bool>(json['isExempt']),
      gstRateBps: serializer.fromJson<int>(json['gstRateBps']),
      taxablePaise: serializer.fromJson<int>(json['taxablePaise']),
      cgstPaise: serializer.fromJson<int>(json['cgstPaise']),
      sgstPaise: serializer.fromJson<int>(json['sgstPaise']),
      igstPaise: serializer.fromJson<int>(json['igstPaise']),
      lineTotalPaise: serializer.fromJson<int>(json['lineTotalPaise']),
      isCustomItem: serializer.fromJson<bool>(json['isCustomItem']),
      version: serializer.fromJson<int>(json['version']),
      localRevision: serializer.fromJson<int>(json['localRevision']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'invoiceId': serializer.toJson<String>(invoiceId),
      'productId': serializer.toJson<String?>(productId),
      'lineOrder': serializer.toJson<int>(lineOrder),
      'itemName': serializer.toJson<String>(itemName),
      'description': serializer.toJson<String?>(description),
      'sku': serializer.toJson<String?>(sku),
      'hsnSac': serializer.toJson<String?>(hsnSac),
      'unitCode': serializer.toJson<String?>(unitCode),
      'quantity': serializer.toJson<double>(quantity),
      'unitPricePaise': serializer.toJson<int>(unitPricePaise),
      'discountType': serializer.toJson<String>(discountType),
      'discountValue': serializer.toJson<int>(discountValue),
      'discountPaise': serializer.toJson<int>(discountPaise),
      'isTaxInclusive': serializer.toJson<bool>(isTaxInclusive),
      'isExempt': serializer.toJson<bool>(isExempt),
      'gstRateBps': serializer.toJson<int>(gstRateBps),
      'taxablePaise': serializer.toJson<int>(taxablePaise),
      'cgstPaise': serializer.toJson<int>(cgstPaise),
      'sgstPaise': serializer.toJson<int>(sgstPaise),
      'igstPaise': serializer.toJson<int>(igstPaise),
      'lineTotalPaise': serializer.toJson<int>(lineTotalPaise),
      'isCustomItem': serializer.toJson<bool>(isCustomItem),
      'version': serializer.toJson<int>(version),
      'localRevision': serializer.toJson<int>(localRevision),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalInvoiceItem copyWith(
          {String? id,
          String? businessId,
          String? invoiceId,
          Value<String?> productId = const Value.absent(),
          int? lineOrder,
          String? itemName,
          Value<String?> description = const Value.absent(),
          Value<String?> sku = const Value.absent(),
          Value<String?> hsnSac = const Value.absent(),
          Value<String?> unitCode = const Value.absent(),
          double? quantity,
          int? unitPricePaise,
          String? discountType,
          int? discountValue,
          int? discountPaise,
          bool? isTaxInclusive,
          bool? isExempt,
          int? gstRateBps,
          int? taxablePaise,
          int? cgstPaise,
          int? sgstPaise,
          int? igstPaise,
          int? lineTotalPaise,
          bool? isCustomItem,
          int? version,
          int? localRevision,
          String? syncStatus,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      LocalInvoiceItem(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        invoiceId: invoiceId ?? this.invoiceId,
        productId: productId.present ? productId.value : this.productId,
        lineOrder: lineOrder ?? this.lineOrder,
        itemName: itemName ?? this.itemName,
        description: description.present ? description.value : this.description,
        sku: sku.present ? sku.value : this.sku,
        hsnSac: hsnSac.present ? hsnSac.value : this.hsnSac,
        unitCode: unitCode.present ? unitCode.value : this.unitCode,
        quantity: quantity ?? this.quantity,
        unitPricePaise: unitPricePaise ?? this.unitPricePaise,
        discountType: discountType ?? this.discountType,
        discountValue: discountValue ?? this.discountValue,
        discountPaise: discountPaise ?? this.discountPaise,
        isTaxInclusive: isTaxInclusive ?? this.isTaxInclusive,
        isExempt: isExempt ?? this.isExempt,
        gstRateBps: gstRateBps ?? this.gstRateBps,
        taxablePaise: taxablePaise ?? this.taxablePaise,
        cgstPaise: cgstPaise ?? this.cgstPaise,
        sgstPaise: sgstPaise ?? this.sgstPaise,
        igstPaise: igstPaise ?? this.igstPaise,
        lineTotalPaise: lineTotalPaise ?? this.lineTotalPaise,
        isCustomItem: isCustomItem ?? this.isCustomItem,
        version: version ?? this.version,
        localRevision: localRevision ?? this.localRevision,
        syncStatus: syncStatus ?? this.syncStatus,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  LocalInvoiceItem copyWithCompanion(LocalInvoiceItemsCompanion data) {
    return LocalInvoiceItem(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      invoiceId: data.invoiceId.present ? data.invoiceId.value : this.invoiceId,
      productId: data.productId.present ? data.productId.value : this.productId,
      lineOrder: data.lineOrder.present ? data.lineOrder.value : this.lineOrder,
      itemName: data.itemName.present ? data.itemName.value : this.itemName,
      description:
          data.description.present ? data.description.value : this.description,
      sku: data.sku.present ? data.sku.value : this.sku,
      hsnSac: data.hsnSac.present ? data.hsnSac.value : this.hsnSac,
      unitCode: data.unitCode.present ? data.unitCode.value : this.unitCode,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitPricePaise: data.unitPricePaise.present
          ? data.unitPricePaise.value
          : this.unitPricePaise,
      discountType: data.discountType.present
          ? data.discountType.value
          : this.discountType,
      discountValue: data.discountValue.present
          ? data.discountValue.value
          : this.discountValue,
      discountPaise: data.discountPaise.present
          ? data.discountPaise.value
          : this.discountPaise,
      isTaxInclusive: data.isTaxInclusive.present
          ? data.isTaxInclusive.value
          : this.isTaxInclusive,
      isExempt: data.isExempt.present ? data.isExempt.value : this.isExempt,
      gstRateBps:
          data.gstRateBps.present ? data.gstRateBps.value : this.gstRateBps,
      taxablePaise: data.taxablePaise.present
          ? data.taxablePaise.value
          : this.taxablePaise,
      cgstPaise: data.cgstPaise.present ? data.cgstPaise.value : this.cgstPaise,
      sgstPaise: data.sgstPaise.present ? data.sgstPaise.value : this.sgstPaise,
      igstPaise: data.igstPaise.present ? data.igstPaise.value : this.igstPaise,
      lineTotalPaise: data.lineTotalPaise.present
          ? data.lineTotalPaise.value
          : this.lineTotalPaise,
      isCustomItem: data.isCustomItem.present
          ? data.isCustomItem.value
          : this.isCustomItem,
      version: data.version.present ? data.version.value : this.version,
      localRevision: data.localRevision.present
          ? data.localRevision.value
          : this.localRevision,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalInvoiceItem(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('productId: $productId, ')
          ..write('lineOrder: $lineOrder, ')
          ..write('itemName: $itemName, ')
          ..write('description: $description, ')
          ..write('sku: $sku, ')
          ..write('hsnSac: $hsnSac, ')
          ..write('unitCode: $unitCode, ')
          ..write('quantity: $quantity, ')
          ..write('unitPricePaise: $unitPricePaise, ')
          ..write('discountType: $discountType, ')
          ..write('discountValue: $discountValue, ')
          ..write('discountPaise: $discountPaise, ')
          ..write('isTaxInclusive: $isTaxInclusive, ')
          ..write('isExempt: $isExempt, ')
          ..write('gstRateBps: $gstRateBps, ')
          ..write('taxablePaise: $taxablePaise, ')
          ..write('cgstPaise: $cgstPaise, ')
          ..write('sgstPaise: $sgstPaise, ')
          ..write('igstPaise: $igstPaise, ')
          ..write('lineTotalPaise: $lineTotalPaise, ')
          ..write('isCustomItem: $isCustomItem, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        businessId,
        invoiceId,
        productId,
        lineOrder,
        itemName,
        description,
        sku,
        hsnSac,
        unitCode,
        quantity,
        unitPricePaise,
        discountType,
        discountValue,
        discountPaise,
        isTaxInclusive,
        isExempt,
        gstRateBps,
        taxablePaise,
        cgstPaise,
        sgstPaise,
        igstPaise,
        lineTotalPaise,
        isCustomItem,
        version,
        localRevision,
        syncStatus,
        createdAt,
        updatedAt,
        deletedAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalInvoiceItem &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.invoiceId == this.invoiceId &&
          other.productId == this.productId &&
          other.lineOrder == this.lineOrder &&
          other.itemName == this.itemName &&
          other.description == this.description &&
          other.sku == this.sku &&
          other.hsnSac == this.hsnSac &&
          other.unitCode == this.unitCode &&
          other.quantity == this.quantity &&
          other.unitPricePaise == this.unitPricePaise &&
          other.discountType == this.discountType &&
          other.discountValue == this.discountValue &&
          other.discountPaise == this.discountPaise &&
          other.isTaxInclusive == this.isTaxInclusive &&
          other.isExempt == this.isExempt &&
          other.gstRateBps == this.gstRateBps &&
          other.taxablePaise == this.taxablePaise &&
          other.cgstPaise == this.cgstPaise &&
          other.sgstPaise == this.sgstPaise &&
          other.igstPaise == this.igstPaise &&
          other.lineTotalPaise == this.lineTotalPaise &&
          other.isCustomItem == this.isCustomItem &&
          other.version == this.version &&
          other.localRevision == this.localRevision &&
          other.syncStatus == this.syncStatus &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class LocalInvoiceItemsCompanion extends UpdateCompanion<LocalInvoiceItem> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> invoiceId;
  final Value<String?> productId;
  final Value<int> lineOrder;
  final Value<String> itemName;
  final Value<String?> description;
  final Value<String?> sku;
  final Value<String?> hsnSac;
  final Value<String?> unitCode;
  final Value<double> quantity;
  final Value<int> unitPricePaise;
  final Value<String> discountType;
  final Value<int> discountValue;
  final Value<int> discountPaise;
  final Value<bool> isTaxInclusive;
  final Value<bool> isExempt;
  final Value<int> gstRateBps;
  final Value<int> taxablePaise;
  final Value<int> cgstPaise;
  final Value<int> sgstPaise;
  final Value<int> igstPaise;
  final Value<int> lineTotalPaise;
  final Value<bool> isCustomItem;
  final Value<int> version;
  final Value<int> localRevision;
  final Value<String> syncStatus;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const LocalInvoiceItemsCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.invoiceId = const Value.absent(),
    this.productId = const Value.absent(),
    this.lineOrder = const Value.absent(),
    this.itemName = const Value.absent(),
    this.description = const Value.absent(),
    this.sku = const Value.absent(),
    this.hsnSac = const Value.absent(),
    this.unitCode = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitPricePaise = const Value.absent(),
    this.discountType = const Value.absent(),
    this.discountValue = const Value.absent(),
    this.discountPaise = const Value.absent(),
    this.isTaxInclusive = const Value.absent(),
    this.isExempt = const Value.absent(),
    this.gstRateBps = const Value.absent(),
    this.taxablePaise = const Value.absent(),
    this.cgstPaise = const Value.absent(),
    this.sgstPaise = const Value.absent(),
    this.igstPaise = const Value.absent(),
    this.lineTotalPaise = const Value.absent(),
    this.isCustomItem = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalInvoiceItemsCompanion.insert({
    required String id,
    required String businessId,
    required String invoiceId,
    this.productId = const Value.absent(),
    this.lineOrder = const Value.absent(),
    required String itemName,
    this.description = const Value.absent(),
    this.sku = const Value.absent(),
    this.hsnSac = const Value.absent(),
    this.unitCode = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitPricePaise = const Value.absent(),
    this.discountType = const Value.absent(),
    this.discountValue = const Value.absent(),
    this.discountPaise = const Value.absent(),
    this.isTaxInclusive = const Value.absent(),
    this.isExempt = const Value.absent(),
    this.gstRateBps = const Value.absent(),
    this.taxablePaise = const Value.absent(),
    this.cgstPaise = const Value.absent(),
    this.sgstPaise = const Value.absent(),
    this.igstPaise = const Value.absent(),
    this.lineTotalPaise = const Value.absent(),
    this.isCustomItem = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        invoiceId = Value(invoiceId),
        itemName = Value(itemName);
  static Insertable<LocalInvoiceItem> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? invoiceId,
    Expression<String>? productId,
    Expression<int>? lineOrder,
    Expression<String>? itemName,
    Expression<String>? description,
    Expression<String>? sku,
    Expression<String>? hsnSac,
    Expression<String>? unitCode,
    Expression<double>? quantity,
    Expression<int>? unitPricePaise,
    Expression<String>? discountType,
    Expression<int>? discountValue,
    Expression<int>? discountPaise,
    Expression<bool>? isTaxInclusive,
    Expression<bool>? isExempt,
    Expression<int>? gstRateBps,
    Expression<int>? taxablePaise,
    Expression<int>? cgstPaise,
    Expression<int>? sgstPaise,
    Expression<int>? igstPaise,
    Expression<int>? lineTotalPaise,
    Expression<bool>? isCustomItem,
    Expression<int>? version,
    Expression<int>? localRevision,
    Expression<String>? syncStatus,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (invoiceId != null) 'invoice_id': invoiceId,
      if (productId != null) 'product_id': productId,
      if (lineOrder != null) 'line_order': lineOrder,
      if (itemName != null) 'item_name': itemName,
      if (description != null) 'description': description,
      if (sku != null) 'sku': sku,
      if (hsnSac != null) 'hsn_sac': hsnSac,
      if (unitCode != null) 'unit_code': unitCode,
      if (quantity != null) 'quantity': quantity,
      if (unitPricePaise != null) 'unit_price_paise': unitPricePaise,
      if (discountType != null) 'discount_type': discountType,
      if (discountValue != null) 'discount_value': discountValue,
      if (discountPaise != null) 'discount_paise': discountPaise,
      if (isTaxInclusive != null) 'is_tax_inclusive': isTaxInclusive,
      if (isExempt != null) 'is_exempt': isExempt,
      if (gstRateBps != null) 'gst_rate_bps': gstRateBps,
      if (taxablePaise != null) 'taxable_paise': taxablePaise,
      if (cgstPaise != null) 'cgst_paise': cgstPaise,
      if (sgstPaise != null) 'sgst_paise': sgstPaise,
      if (igstPaise != null) 'igst_paise': igstPaise,
      if (lineTotalPaise != null) 'line_total_paise': lineTotalPaise,
      if (isCustomItem != null) 'is_custom_item': isCustomItem,
      if (version != null) 'version': version,
      if (localRevision != null) 'local_revision': localRevision,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalInvoiceItemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? invoiceId,
      Value<String?>? productId,
      Value<int>? lineOrder,
      Value<String>? itemName,
      Value<String?>? description,
      Value<String?>? sku,
      Value<String?>? hsnSac,
      Value<String?>? unitCode,
      Value<double>? quantity,
      Value<int>? unitPricePaise,
      Value<String>? discountType,
      Value<int>? discountValue,
      Value<int>? discountPaise,
      Value<bool>? isTaxInclusive,
      Value<bool>? isExempt,
      Value<int>? gstRateBps,
      Value<int>? taxablePaise,
      Value<int>? cgstPaise,
      Value<int>? sgstPaise,
      Value<int>? igstPaise,
      Value<int>? lineTotalPaise,
      Value<bool>? isCustomItem,
      Value<int>? version,
      Value<int>? localRevision,
      Value<String>? syncStatus,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return LocalInvoiceItemsCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      invoiceId: invoiceId ?? this.invoiceId,
      productId: productId ?? this.productId,
      lineOrder: lineOrder ?? this.lineOrder,
      itemName: itemName ?? this.itemName,
      description: description ?? this.description,
      sku: sku ?? this.sku,
      hsnSac: hsnSac ?? this.hsnSac,
      unitCode: unitCode ?? this.unitCode,
      quantity: quantity ?? this.quantity,
      unitPricePaise: unitPricePaise ?? this.unitPricePaise,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
      discountPaise: discountPaise ?? this.discountPaise,
      isTaxInclusive: isTaxInclusive ?? this.isTaxInclusive,
      isExempt: isExempt ?? this.isExempt,
      gstRateBps: gstRateBps ?? this.gstRateBps,
      taxablePaise: taxablePaise ?? this.taxablePaise,
      cgstPaise: cgstPaise ?? this.cgstPaise,
      sgstPaise: sgstPaise ?? this.sgstPaise,
      igstPaise: igstPaise ?? this.igstPaise,
      lineTotalPaise: lineTotalPaise ?? this.lineTotalPaise,
      isCustomItem: isCustomItem ?? this.isCustomItem,
      version: version ?? this.version,
      localRevision: localRevision ?? this.localRevision,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (invoiceId.present) {
      map['invoice_id'] = Variable<String>(invoiceId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (lineOrder.present) {
      map['line_order'] = Variable<int>(lineOrder.value);
    }
    if (itemName.present) {
      map['item_name'] = Variable<String>(itemName.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (sku.present) {
      map['sku'] = Variable<String>(sku.value);
    }
    if (hsnSac.present) {
      map['hsn_sac'] = Variable<String>(hsnSac.value);
    }
    if (unitCode.present) {
      map['unit_code'] = Variable<String>(unitCode.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unitPricePaise.present) {
      map['unit_price_paise'] = Variable<int>(unitPricePaise.value);
    }
    if (discountType.present) {
      map['discount_type'] = Variable<String>(discountType.value);
    }
    if (discountValue.present) {
      map['discount_value'] = Variable<int>(discountValue.value);
    }
    if (discountPaise.present) {
      map['discount_paise'] = Variable<int>(discountPaise.value);
    }
    if (isTaxInclusive.present) {
      map['is_tax_inclusive'] = Variable<bool>(isTaxInclusive.value);
    }
    if (isExempt.present) {
      map['is_exempt'] = Variable<bool>(isExempt.value);
    }
    if (gstRateBps.present) {
      map['gst_rate_bps'] = Variable<int>(gstRateBps.value);
    }
    if (taxablePaise.present) {
      map['taxable_paise'] = Variable<int>(taxablePaise.value);
    }
    if (cgstPaise.present) {
      map['cgst_paise'] = Variable<int>(cgstPaise.value);
    }
    if (sgstPaise.present) {
      map['sgst_paise'] = Variable<int>(sgstPaise.value);
    }
    if (igstPaise.present) {
      map['igst_paise'] = Variable<int>(igstPaise.value);
    }
    if (lineTotalPaise.present) {
      map['line_total_paise'] = Variable<int>(lineTotalPaise.value);
    }
    if (isCustomItem.present) {
      map['is_custom_item'] = Variable<bool>(isCustomItem.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (localRevision.present) {
      map['local_revision'] = Variable<int>(localRevision.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalInvoiceItemsCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('productId: $productId, ')
          ..write('lineOrder: $lineOrder, ')
          ..write('itemName: $itemName, ')
          ..write('description: $description, ')
          ..write('sku: $sku, ')
          ..write('hsnSac: $hsnSac, ')
          ..write('unitCode: $unitCode, ')
          ..write('quantity: $quantity, ')
          ..write('unitPricePaise: $unitPricePaise, ')
          ..write('discountType: $discountType, ')
          ..write('discountValue: $discountValue, ')
          ..write('discountPaise: $discountPaise, ')
          ..write('isTaxInclusive: $isTaxInclusive, ')
          ..write('isExempt: $isExempt, ')
          ..write('gstRateBps: $gstRateBps, ')
          ..write('taxablePaise: $taxablePaise, ')
          ..write('cgstPaise: $cgstPaise, ')
          ..write('sgstPaise: $sgstPaise, ')
          ..write('igstPaise: $igstPaise, ')
          ..write('lineTotalPaise: $lineTotalPaise, ')
          ..write('isCustomItem: $isCustomItem, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalInvoicePaymentsTable extends LocalInvoicePayments
    with TableInfo<$LocalInvoicePaymentsTable, LocalInvoicePayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalInvoicePaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _invoiceIdMeta =
      const VerificationMeta('invoiceId');
  @override
  late final GeneratedColumn<String> invoiceId = GeneratedColumn<String>(
      'invoice_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES local_invoices (id) ON DELETE CASCADE'));
  static const VerificationMeta _customerIdMeta =
      const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
      'customer_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _recordedByMeta =
      const VerificationMeta('recordedBy');
  @override
  late final GeneratedColumn<String> recordedBy = GeneratedColumn<String>(
      'recorded_by', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
      'mode', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('CASH'));
  static const VerificationMeta _amountPaiseMeta =
      const VerificationMeta('amountPaise');
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
      'amount_paise', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _isRefundMeta =
      const VerificationMeta('isRefund');
  @override
  late final GeneratedColumn<bool> isRefund = GeneratedColumn<bool>(
      'is_refund', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_refund" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('VERIFIED'));
  static const VerificationMeta _paymentSourceMeta =
      const VerificationMeta('paymentSource');
  @override
  late final GeneratedColumn<String> paymentSource = GeneratedColumn<String>(
      'payment_source', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('LOCALLY_RECORDED'));
  static const VerificationMeta _referenceNoMeta =
      const VerificationMeta('referenceNo');
  @override
  late final GeneratedColumn<String> referenceNo = GeneratedColumn<String>(
      'reference_no', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _idempotencyKeyMeta =
      const VerificationMeta('idempotencyKey');
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
      'idempotency_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _paidAtMeta = const VerificationMeta('paidAt');
  @override
  late final GeneratedColumn<DateTime> paidAt = GeneratedColumn<DateTime>(
      'paid_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _localRevisionMeta =
      const VerificationMeta('localRevision');
  @override
  late final GeneratedColumn<int> localRevision = GeneratedColumn<int>(
      'local_revision', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDING'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        invoiceId,
        customerId,
        recordedBy,
        mode,
        amountPaise,
        isRefund,
        status,
        paymentSource,
        referenceNo,
        idempotencyKey,
        notes,
        paidAt,
        version,
        localRevision,
        syncStatus,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_invoice_payments';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalInvoicePayment> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('invoice_id')) {
      context.handle(_invoiceIdMeta,
          invoiceId.isAcceptableOrUnknown(data['invoice_id']!, _invoiceIdMeta));
    } else if (isInserting) {
      context.missing(_invoiceIdMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
          _customerIdMeta,
          customerId.isAcceptableOrUnknown(
              data['customer_id']!, _customerIdMeta));
    }
    if (data.containsKey('recorded_by')) {
      context.handle(
          _recordedByMeta,
          recordedBy.isAcceptableOrUnknown(
              data['recorded_by']!, _recordedByMeta));
    }
    if (data.containsKey('mode')) {
      context.handle(
          _modeMeta, mode.isAcceptableOrUnknown(data['mode']!, _modeMeta));
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
          _amountPaiseMeta,
          amountPaise.isAcceptableOrUnknown(
              data['amount_paise']!, _amountPaiseMeta));
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('is_refund')) {
      context.handle(_isRefundMeta,
          isRefund.isAcceptableOrUnknown(data['is_refund']!, _isRefundMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('payment_source')) {
      context.handle(
          _paymentSourceMeta,
          paymentSource.isAcceptableOrUnknown(
              data['payment_source']!, _paymentSourceMeta));
    }
    if (data.containsKey('reference_no')) {
      context.handle(
          _referenceNoMeta,
          referenceNo.isAcceptableOrUnknown(
              data['reference_no']!, _referenceNoMeta));
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
          _idempotencyKeyMeta,
          idempotencyKey.isAcceptableOrUnknown(
              data['idempotency_key']!, _idempotencyKeyMeta));
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('paid_at')) {
      context.handle(_paidAtMeta,
          paidAt.isAcceptableOrUnknown(data['paid_at']!, _paidAtMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('local_revision')) {
      context.handle(
          _localRevisionMeta,
          localRevision.isAcceptableOrUnknown(
              data['local_revision']!, _localRevisionMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalInvoicePayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalInvoicePayment(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      invoiceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}invoice_id'])!,
      customerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}customer_id']),
      recordedBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}recorded_by']),
      mode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mode'])!,
      amountPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_paise'])!,
      isRefund: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_refund'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      paymentSource: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payment_source'])!,
      referenceNo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reference_no']),
      idempotencyKey: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}idempotency_key'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      paidAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}paid_at'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      localRevision: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}local_revision'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $LocalInvoicePaymentsTable createAlias(String alias) {
    return $LocalInvoicePaymentsTable(attachedDatabase, alias);
  }
}

class LocalInvoicePayment extends DataClass
    implements Insertable<LocalInvoicePayment> {
  final String id;
  final String businessId;
  final String invoiceId;
  final String? customerId;
  final String? recordedBy;
  final String mode;
  final int amountPaise;
  final bool isRefund;
  final String status;
  final String paymentSource;
  final String? referenceNo;
  final String idempotencyKey;
  final String? notes;
  final DateTime paidAt;
  final int version;
  final int localRevision;
  final String syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const LocalInvoicePayment(
      {required this.id,
      required this.businessId,
      required this.invoiceId,
      this.customerId,
      this.recordedBy,
      required this.mode,
      required this.amountPaise,
      required this.isRefund,
      required this.status,
      required this.paymentSource,
      this.referenceNo,
      required this.idempotencyKey,
      this.notes,
      required this.paidAt,
      required this.version,
      required this.localRevision,
      required this.syncStatus,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['invoice_id'] = Variable<String>(invoiceId);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    if (!nullToAbsent || recordedBy != null) {
      map['recorded_by'] = Variable<String>(recordedBy);
    }
    map['mode'] = Variable<String>(mode);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['is_refund'] = Variable<bool>(isRefund);
    map['status'] = Variable<String>(status);
    map['payment_source'] = Variable<String>(paymentSource);
    if (!nullToAbsent || referenceNo != null) {
      map['reference_no'] = Variable<String>(referenceNo);
    }
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['paid_at'] = Variable<DateTime>(paidAt);
    map['version'] = Variable<int>(version);
    map['local_revision'] = Variable<int>(localRevision);
    map['sync_status'] = Variable<String>(syncStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  LocalInvoicePaymentsCompanion toCompanion(bool nullToAbsent) {
    return LocalInvoicePaymentsCompanion(
      id: Value(id),
      businessId: Value(businessId),
      invoiceId: Value(invoiceId),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      recordedBy: recordedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(recordedBy),
      mode: Value(mode),
      amountPaise: Value(amountPaise),
      isRefund: Value(isRefund),
      status: Value(status),
      paymentSource: Value(paymentSource),
      referenceNo: referenceNo == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceNo),
      idempotencyKey: Value(idempotencyKey),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      paidAt: Value(paidAt),
      version: Value(version),
      localRevision: Value(localRevision),
      syncStatus: Value(syncStatus),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalInvoicePayment.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalInvoicePayment(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      invoiceId: serializer.fromJson<String>(json['invoiceId']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      recordedBy: serializer.fromJson<String?>(json['recordedBy']),
      mode: serializer.fromJson<String>(json['mode']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      isRefund: serializer.fromJson<bool>(json['isRefund']),
      status: serializer.fromJson<String>(json['status']),
      paymentSource: serializer.fromJson<String>(json['paymentSource']),
      referenceNo: serializer.fromJson<String?>(json['referenceNo']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      notes: serializer.fromJson<String?>(json['notes']),
      paidAt: serializer.fromJson<DateTime>(json['paidAt']),
      version: serializer.fromJson<int>(json['version']),
      localRevision: serializer.fromJson<int>(json['localRevision']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'invoiceId': serializer.toJson<String>(invoiceId),
      'customerId': serializer.toJson<String?>(customerId),
      'recordedBy': serializer.toJson<String?>(recordedBy),
      'mode': serializer.toJson<String>(mode),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'isRefund': serializer.toJson<bool>(isRefund),
      'status': serializer.toJson<String>(status),
      'paymentSource': serializer.toJson<String>(paymentSource),
      'referenceNo': serializer.toJson<String?>(referenceNo),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'notes': serializer.toJson<String?>(notes),
      'paidAt': serializer.toJson<DateTime>(paidAt),
      'version': serializer.toJson<int>(version),
      'localRevision': serializer.toJson<int>(localRevision),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalInvoicePayment copyWith(
          {String? id,
          String? businessId,
          String? invoiceId,
          Value<String?> customerId = const Value.absent(),
          Value<String?> recordedBy = const Value.absent(),
          String? mode,
          int? amountPaise,
          bool? isRefund,
          String? status,
          String? paymentSource,
          Value<String?> referenceNo = const Value.absent(),
          String? idempotencyKey,
          Value<String?> notes = const Value.absent(),
          DateTime? paidAt,
          int? version,
          int? localRevision,
          String? syncStatus,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      LocalInvoicePayment(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        invoiceId: invoiceId ?? this.invoiceId,
        customerId: customerId.present ? customerId.value : this.customerId,
        recordedBy: recordedBy.present ? recordedBy.value : this.recordedBy,
        mode: mode ?? this.mode,
        amountPaise: amountPaise ?? this.amountPaise,
        isRefund: isRefund ?? this.isRefund,
        status: status ?? this.status,
        paymentSource: paymentSource ?? this.paymentSource,
        referenceNo: referenceNo.present ? referenceNo.value : this.referenceNo,
        idempotencyKey: idempotencyKey ?? this.idempotencyKey,
        notes: notes.present ? notes.value : this.notes,
        paidAt: paidAt ?? this.paidAt,
        version: version ?? this.version,
        localRevision: localRevision ?? this.localRevision,
        syncStatus: syncStatus ?? this.syncStatus,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  LocalInvoicePayment copyWithCompanion(LocalInvoicePaymentsCompanion data) {
    return LocalInvoicePayment(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      invoiceId: data.invoiceId.present ? data.invoiceId.value : this.invoiceId,
      customerId:
          data.customerId.present ? data.customerId.value : this.customerId,
      recordedBy:
          data.recordedBy.present ? data.recordedBy.value : this.recordedBy,
      mode: data.mode.present ? data.mode.value : this.mode,
      amountPaise:
          data.amountPaise.present ? data.amountPaise.value : this.amountPaise,
      isRefund: data.isRefund.present ? data.isRefund.value : this.isRefund,
      status: data.status.present ? data.status.value : this.status,
      paymentSource: data.paymentSource.present
          ? data.paymentSource.value
          : this.paymentSource,
      referenceNo:
          data.referenceNo.present ? data.referenceNo.value : this.referenceNo,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      notes: data.notes.present ? data.notes.value : this.notes,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
      version: data.version.present ? data.version.value : this.version,
      localRevision: data.localRevision.present
          ? data.localRevision.value
          : this.localRevision,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalInvoicePayment(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('customerId: $customerId, ')
          ..write('recordedBy: $recordedBy, ')
          ..write('mode: $mode, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('isRefund: $isRefund, ')
          ..write('status: $status, ')
          ..write('paymentSource: $paymentSource, ')
          ..write('referenceNo: $referenceNo, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('notes: $notes, ')
          ..write('paidAt: $paidAt, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      businessId,
      invoiceId,
      customerId,
      recordedBy,
      mode,
      amountPaise,
      isRefund,
      status,
      paymentSource,
      referenceNo,
      idempotencyKey,
      notes,
      paidAt,
      version,
      localRevision,
      syncStatus,
      createdAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalInvoicePayment &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.invoiceId == this.invoiceId &&
          other.customerId == this.customerId &&
          other.recordedBy == this.recordedBy &&
          other.mode == this.mode &&
          other.amountPaise == this.amountPaise &&
          other.isRefund == this.isRefund &&
          other.status == this.status &&
          other.paymentSource == this.paymentSource &&
          other.referenceNo == this.referenceNo &&
          other.idempotencyKey == this.idempotencyKey &&
          other.notes == this.notes &&
          other.paidAt == this.paidAt &&
          other.version == this.version &&
          other.localRevision == this.localRevision &&
          other.syncStatus == this.syncStatus &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class LocalInvoicePaymentsCompanion
    extends UpdateCompanion<LocalInvoicePayment> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> invoiceId;
  final Value<String?> customerId;
  final Value<String?> recordedBy;
  final Value<String> mode;
  final Value<int> amountPaise;
  final Value<bool> isRefund;
  final Value<String> status;
  final Value<String> paymentSource;
  final Value<String?> referenceNo;
  final Value<String> idempotencyKey;
  final Value<String?> notes;
  final Value<DateTime> paidAt;
  final Value<int> version;
  final Value<int> localRevision;
  final Value<String> syncStatus;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const LocalInvoicePaymentsCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.invoiceId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.recordedBy = const Value.absent(),
    this.mode = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.isRefund = const Value.absent(),
    this.status = const Value.absent(),
    this.paymentSource = const Value.absent(),
    this.referenceNo = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.notes = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalInvoicePaymentsCompanion.insert({
    required String id,
    required String businessId,
    required String invoiceId,
    this.customerId = const Value.absent(),
    this.recordedBy = const Value.absent(),
    this.mode = const Value.absent(),
    required int amountPaise,
    this.isRefund = const Value.absent(),
    this.status = const Value.absent(),
    this.paymentSource = const Value.absent(),
    this.referenceNo = const Value.absent(),
    required String idempotencyKey,
    this.notes = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.version = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        invoiceId = Value(invoiceId),
        amountPaise = Value(amountPaise),
        idempotencyKey = Value(idempotencyKey);
  static Insertable<LocalInvoicePayment> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? invoiceId,
    Expression<String>? customerId,
    Expression<String>? recordedBy,
    Expression<String>? mode,
    Expression<int>? amountPaise,
    Expression<bool>? isRefund,
    Expression<String>? status,
    Expression<String>? paymentSource,
    Expression<String>? referenceNo,
    Expression<String>? idempotencyKey,
    Expression<String>? notes,
    Expression<DateTime>? paidAt,
    Expression<int>? version,
    Expression<int>? localRevision,
    Expression<String>? syncStatus,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (invoiceId != null) 'invoice_id': invoiceId,
      if (customerId != null) 'customer_id': customerId,
      if (recordedBy != null) 'recorded_by': recordedBy,
      if (mode != null) 'mode': mode,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (isRefund != null) 'is_refund': isRefund,
      if (status != null) 'status': status,
      if (paymentSource != null) 'payment_source': paymentSource,
      if (referenceNo != null) 'reference_no': referenceNo,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (notes != null) 'notes': notes,
      if (paidAt != null) 'paid_at': paidAt,
      if (version != null) 'version': version,
      if (localRevision != null) 'local_revision': localRevision,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalInvoicePaymentsCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? invoiceId,
      Value<String?>? customerId,
      Value<String?>? recordedBy,
      Value<String>? mode,
      Value<int>? amountPaise,
      Value<bool>? isRefund,
      Value<String>? status,
      Value<String>? paymentSource,
      Value<String?>? referenceNo,
      Value<String>? idempotencyKey,
      Value<String?>? notes,
      Value<DateTime>? paidAt,
      Value<int>? version,
      Value<int>? localRevision,
      Value<String>? syncStatus,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return LocalInvoicePaymentsCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      invoiceId: invoiceId ?? this.invoiceId,
      customerId: customerId ?? this.customerId,
      recordedBy: recordedBy ?? this.recordedBy,
      mode: mode ?? this.mode,
      amountPaise: amountPaise ?? this.amountPaise,
      isRefund: isRefund ?? this.isRefund,
      status: status ?? this.status,
      paymentSource: paymentSource ?? this.paymentSource,
      referenceNo: referenceNo ?? this.referenceNo,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      notes: notes ?? this.notes,
      paidAt: paidAt ?? this.paidAt,
      version: version ?? this.version,
      localRevision: localRevision ?? this.localRevision,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (invoiceId.present) {
      map['invoice_id'] = Variable<String>(invoiceId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (recordedBy.present) {
      map['recorded_by'] = Variable<String>(recordedBy.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (isRefund.present) {
      map['is_refund'] = Variable<bool>(isRefund.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (paymentSource.present) {
      map['payment_source'] = Variable<String>(paymentSource.value);
    }
    if (referenceNo.present) {
      map['reference_no'] = Variable<String>(referenceNo.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (paidAt.present) {
      map['paid_at'] = Variable<DateTime>(paidAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (localRevision.present) {
      map['local_revision'] = Variable<int>(localRevision.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalInvoicePaymentsCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('customerId: $customerId, ')
          ..write('recordedBy: $recordedBy, ')
          ..write('mode: $mode, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('isRefund: $isRefund, ')
          ..write('status: $status, ')
          ..write('paymentSource: $paymentSource, ')
          ..write('referenceNo: $referenceNo, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('notes: $notes, ')
          ..write('paidAt: $paidAt, ')
          ..write('version: $version, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, SyncOutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _operationIdMeta =
      const VerificationMeta('operationId');
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
      'operation_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
      'entity_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
      'action', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _baseVersionMeta =
      const VerificationMeta('baseVersion');
  @override
  late final GeneratedColumn<int> baseVersion = GeneratedColumn<int>(
      'base_version', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDING'));
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _nextRetryAtMeta =
      const VerificationMeta('nextRetryAt');
  @override
  late final GeneratedColumn<DateTime> nextRetryAt = GeneratedColumn<DateTime>(
      'next_retry_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _conflictServerJsonMeta =
      const VerificationMeta('conflictServerJson');
  @override
  late final GeneratedColumn<String> conflictServerJson =
      GeneratedColumn<String>('conflict_server_json', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        operationId,
        businessId,
        entityType,
        entityId,
        action,
        baseVersion,
        payloadJson,
        status,
        retryCount,
        nextRetryAt,
        lastError,
        conflictServerJson,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(Insertable<SyncOutboxData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('operation_id')) {
      context.handle(
          _operationIdMeta,
          operationId.isAcceptableOrUnknown(
              data['operation_id']!, _operationIdMeta));
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(_actionMeta,
          action.isAcceptableOrUnknown(data['action']!, _actionMeta));
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('base_version')) {
      context.handle(
          _baseVersionMeta,
          baseVersion.isAcceptableOrUnknown(
              data['base_version']!, _baseVersionMeta));
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('retry_count')) {
      context.handle(
          _retryCountMeta,
          retryCount.isAcceptableOrUnknown(
              data['retry_count']!, _retryCountMeta));
    }
    if (data.containsKey('next_retry_at')) {
      context.handle(
          _nextRetryAtMeta,
          nextRetryAt.isAcceptableOrUnknown(
              data['next_retry_at']!, _nextRetryAtMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('conflict_server_json')) {
      context.handle(
          _conflictServerJsonMeta,
          conflictServerJson.isAcceptableOrUnknown(
              data['conflict_server_json']!, _conflictServerJsonMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {operationId};
  @override
  SyncOutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxData(
      operationId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}operation_id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id'])!,
      action: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}action'])!,
      baseVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}base_version']),
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      nextRetryAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}next_retry_at']),
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      conflictServerJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}conflict_server_json']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxData extends DataClass implements Insertable<SyncOutboxData> {
  final String operationId;
  final String businessId;
  final String entityType;
  final String entityId;
  final String action;
  final int? baseVersion;
  final String payloadJson;
  final String status;
  final int retryCount;
  final DateTime? nextRetryAt;
  final String? lastError;
  final String? conflictServerJson;
  final DateTime createdAt;
  const SyncOutboxData(
      {required this.operationId,
      required this.businessId,
      required this.entityType,
      required this.entityId,
      required this.action,
      this.baseVersion,
      required this.payloadJson,
      required this.status,
      required this.retryCount,
      this.nextRetryAt,
      this.lastError,
      this.conflictServerJson,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['operation_id'] = Variable<String>(operationId);
    map['business_id'] = Variable<String>(businessId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['action'] = Variable<String>(action);
    if (!nullToAbsent || baseVersion != null) {
      map['base_version'] = Variable<int>(baseVersion);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    map['status'] = Variable<String>(status);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || nextRetryAt != null) {
      map['next_retry_at'] = Variable<DateTime>(nextRetryAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || conflictServerJson != null) {
      map['conflict_server_json'] = Variable<String>(conflictServerJson);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      operationId: Value(operationId),
      businessId: Value(businessId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      action: Value(action),
      baseVersion: baseVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(baseVersion),
      payloadJson: Value(payloadJson),
      status: Value(status),
      retryCount: Value(retryCount),
      nextRetryAt: nextRetryAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextRetryAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      conflictServerJson: conflictServerJson == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictServerJson),
      createdAt: Value(createdAt),
    );
  }

  factory SyncOutboxData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxData(
      operationId: serializer.fromJson<String>(json['operationId']),
      businessId: serializer.fromJson<String>(json['businessId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      action: serializer.fromJson<String>(json['action']),
      baseVersion: serializer.fromJson<int?>(json['baseVersion']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      status: serializer.fromJson<String>(json['status']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      nextRetryAt: serializer.fromJson<DateTime?>(json['nextRetryAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      conflictServerJson:
          serializer.fromJson<String?>(json['conflictServerJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'operationId': serializer.toJson<String>(operationId),
      'businessId': serializer.toJson<String>(businessId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'action': serializer.toJson<String>(action),
      'baseVersion': serializer.toJson<int?>(baseVersion),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'status': serializer.toJson<String>(status),
      'retryCount': serializer.toJson<int>(retryCount),
      'nextRetryAt': serializer.toJson<DateTime?>(nextRetryAt),
      'lastError': serializer.toJson<String?>(lastError),
      'conflictServerJson': serializer.toJson<String?>(conflictServerJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SyncOutboxData copyWith(
          {String? operationId,
          String? businessId,
          String? entityType,
          String? entityId,
          String? action,
          Value<int?> baseVersion = const Value.absent(),
          String? payloadJson,
          String? status,
          int? retryCount,
          Value<DateTime?> nextRetryAt = const Value.absent(),
          Value<String?> lastError = const Value.absent(),
          Value<String?> conflictServerJson = const Value.absent(),
          DateTime? createdAt}) =>
      SyncOutboxData(
        operationId: operationId ?? this.operationId,
        businessId: businessId ?? this.businessId,
        entityType: entityType ?? this.entityType,
        entityId: entityId ?? this.entityId,
        action: action ?? this.action,
        baseVersion: baseVersion.present ? baseVersion.value : this.baseVersion,
        payloadJson: payloadJson ?? this.payloadJson,
        status: status ?? this.status,
        retryCount: retryCount ?? this.retryCount,
        nextRetryAt: nextRetryAt.present ? nextRetryAt.value : this.nextRetryAt,
        lastError: lastError.present ? lastError.value : this.lastError,
        conflictServerJson: conflictServerJson.present
            ? conflictServerJson.value
            : this.conflictServerJson,
        createdAt: createdAt ?? this.createdAt,
      );
  SyncOutboxData copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxData(
      operationId:
          data.operationId.present ? data.operationId.value : this.operationId,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      action: data.action.present ? data.action.value : this.action,
      baseVersion:
          data.baseVersion.present ? data.baseVersion.value : this.baseVersion,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      status: data.status.present ? data.status.value : this.status,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      nextRetryAt:
          data.nextRetryAt.present ? data.nextRetryAt.value : this.nextRetryAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      conflictServerJson: data.conflictServerJson.present
          ? data.conflictServerJson.value
          : this.conflictServerJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxData(')
          ..write('operationId: $operationId, ')
          ..write('businessId: $businessId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('action: $action, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastError: $lastError, ')
          ..write('conflictServerJson: $conflictServerJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      operationId,
      businessId,
      entityType,
      entityId,
      action,
      baseVersion,
      payloadJson,
      status,
      retryCount,
      nextRetryAt,
      lastError,
      conflictServerJson,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxData &&
          other.operationId == this.operationId &&
          other.businessId == this.businessId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.action == this.action &&
          other.baseVersion == this.baseVersion &&
          other.payloadJson == this.payloadJson &&
          other.status == this.status &&
          other.retryCount == this.retryCount &&
          other.nextRetryAt == this.nextRetryAt &&
          other.lastError == this.lastError &&
          other.conflictServerJson == this.conflictServerJson &&
          other.createdAt == this.createdAt);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxData> {
  final Value<String> operationId;
  final Value<String> businessId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> action;
  final Value<int?> baseVersion;
  final Value<String> payloadJson;
  final Value<String> status;
  final Value<int> retryCount;
  final Value<DateTime?> nextRetryAt;
  final Value<String?> lastError;
  final Value<String?> conflictServerJson;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SyncOutboxCompanion({
    this.operationId = const Value.absent(),
    this.businessId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.action = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.conflictServerJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    required String operationId,
    required String businessId,
    required String entityType,
    required String entityId,
    required String action,
    this.baseVersion = const Value.absent(),
    required String payloadJson,
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.conflictServerJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : operationId = Value(operationId),
        businessId = Value(businessId),
        entityType = Value(entityType),
        entityId = Value(entityId),
        action = Value(action),
        payloadJson = Value(payloadJson);
  static Insertable<SyncOutboxData> custom({
    Expression<String>? operationId,
    Expression<String>? businessId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? action,
    Expression<int>? baseVersion,
    Expression<String>? payloadJson,
    Expression<String>? status,
    Expression<int>? retryCount,
    Expression<DateTime>? nextRetryAt,
    Expression<String>? lastError,
    Expression<String>? conflictServerJson,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (operationId != null) 'operation_id': operationId,
      if (businessId != null) 'business_id': businessId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (action != null) 'action': action,
      if (baseVersion != null) 'base_version': baseVersion,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (status != null) 'status': status,
      if (retryCount != null) 'retry_count': retryCount,
      if (nextRetryAt != null) 'next_retry_at': nextRetryAt,
      if (lastError != null) 'last_error': lastError,
      if (conflictServerJson != null)
        'conflict_server_json': conflictServerJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncOutboxCompanion copyWith(
      {Value<String>? operationId,
      Value<String>? businessId,
      Value<String>? entityType,
      Value<String>? entityId,
      Value<String>? action,
      Value<int?>? baseVersion,
      Value<String>? payloadJson,
      Value<String>? status,
      Value<int>? retryCount,
      Value<DateTime?>? nextRetryAt,
      Value<String?>? lastError,
      Value<String?>? conflictServerJson,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return SyncOutboxCompanion(
      operationId: operationId ?? this.operationId,
      businessId: businessId ?? this.businessId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      action: action ?? this.action,
      baseVersion: baseVersion ?? this.baseVersion,
      payloadJson: payloadJson ?? this.payloadJson,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      nextRetryAt: nextRetryAt ?? this.nextRetryAt,
      lastError: lastError ?? this.lastError,
      conflictServerJson: conflictServerJson ?? this.conflictServerJson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (baseVersion.present) {
      map['base_version'] = Variable<int>(baseVersion.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (nextRetryAt.present) {
      map['next_retry_at'] = Variable<DateTime>(nextRetryAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (conflictServerJson.present) {
      map['conflict_server_json'] = Variable<String>(conflictServerJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('operationId: $operationId, ')
          ..write('businessId: $businessId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('action: $action, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastError: $lastError, ')
          ..write('conflictServerJson: $conflictServerJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncMetaTable extends SyncMeta
    with TableInfo<$SyncMetaTable, SyncMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lastPullAtMeta =
      const VerificationMeta('lastPullAt');
  @override
  late final GeneratedColumn<DateTime> lastPullAt = GeneratedColumn<DateTime>(
      'last_pull_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastPushAtMeta =
      const VerificationMeta('lastPushAt');
  @override
  late final GeneratedColumn<DateTime> lastPushAt = GeneratedColumn<DateTime>(
      'last_push_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [businessId, lastPullAt, lastPushAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_meta';
  @override
  VerificationContext validateIntegrity(Insertable<SyncMetaData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('last_pull_at')) {
      context.handle(
          _lastPullAtMeta,
          lastPullAt.isAcceptableOrUnknown(
              data['last_pull_at']!, _lastPullAtMeta));
    }
    if (data.containsKey('last_push_at')) {
      context.handle(
          _lastPushAtMeta,
          lastPushAt.isAcceptableOrUnknown(
              data['last_push_at']!, _lastPushAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {businessId};
  @override
  SyncMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetaData(
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      lastPullAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}last_pull_at']),
      lastPushAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}last_push_at']),
    );
  }

  @override
  $SyncMetaTable createAlias(String alias) {
    return $SyncMetaTable(attachedDatabase, alias);
  }
}

class SyncMetaData extends DataClass implements Insertable<SyncMetaData> {
  final String businessId;
  final DateTime? lastPullAt;
  final DateTime? lastPushAt;
  const SyncMetaData(
      {required this.businessId, this.lastPullAt, this.lastPushAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['business_id'] = Variable<String>(businessId);
    if (!nullToAbsent || lastPullAt != null) {
      map['last_pull_at'] = Variable<DateTime>(lastPullAt);
    }
    if (!nullToAbsent || lastPushAt != null) {
      map['last_push_at'] = Variable<DateTime>(lastPushAt);
    }
    return map;
  }

  SyncMetaCompanion toCompanion(bool nullToAbsent) {
    return SyncMetaCompanion(
      businessId: Value(businessId),
      lastPullAt: lastPullAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPullAt),
      lastPushAt: lastPushAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPushAt),
    );
  }

  factory SyncMetaData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetaData(
      businessId: serializer.fromJson<String>(json['businessId']),
      lastPullAt: serializer.fromJson<DateTime?>(json['lastPullAt']),
      lastPushAt: serializer.fromJson<DateTime?>(json['lastPushAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'businessId': serializer.toJson<String>(businessId),
      'lastPullAt': serializer.toJson<DateTime?>(lastPullAt),
      'lastPushAt': serializer.toJson<DateTime?>(lastPushAt),
    };
  }

  SyncMetaData copyWith(
          {String? businessId,
          Value<DateTime?> lastPullAt = const Value.absent(),
          Value<DateTime?> lastPushAt = const Value.absent()}) =>
      SyncMetaData(
        businessId: businessId ?? this.businessId,
        lastPullAt: lastPullAt.present ? lastPullAt.value : this.lastPullAt,
        lastPushAt: lastPushAt.present ? lastPushAt.value : this.lastPushAt,
      );
  SyncMetaData copyWithCompanion(SyncMetaCompanion data) {
    return SyncMetaData(
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      lastPullAt:
          data.lastPullAt.present ? data.lastPullAt.value : this.lastPullAt,
      lastPushAt:
          data.lastPushAt.present ? data.lastPushAt.value : this.lastPushAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetaData(')
          ..write('businessId: $businessId, ')
          ..write('lastPullAt: $lastPullAt, ')
          ..write('lastPushAt: $lastPushAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(businessId, lastPullAt, lastPushAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetaData &&
          other.businessId == this.businessId &&
          other.lastPullAt == this.lastPullAt &&
          other.lastPushAt == this.lastPushAt);
}

class SyncMetaCompanion extends UpdateCompanion<SyncMetaData> {
  final Value<String> businessId;
  final Value<DateTime?> lastPullAt;
  final Value<DateTime?> lastPushAt;
  final Value<int> rowid;
  const SyncMetaCompanion({
    this.businessId = const Value.absent(),
    this.lastPullAt = const Value.absent(),
    this.lastPushAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetaCompanion.insert({
    required String businessId,
    this.lastPullAt = const Value.absent(),
    this.lastPushAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : businessId = Value(businessId);
  static Insertable<SyncMetaData> custom({
    Expression<String>? businessId,
    Expression<DateTime>? lastPullAt,
    Expression<DateTime>? lastPushAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (businessId != null) 'business_id': businessId,
      if (lastPullAt != null) 'last_pull_at': lastPullAt,
      if (lastPushAt != null) 'last_push_at': lastPushAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMetaCompanion copyWith(
      {Value<String>? businessId,
      Value<DateTime?>? lastPullAt,
      Value<DateTime?>? lastPushAt,
      Value<int>? rowid}) {
    return SyncMetaCompanion(
      businessId: businessId ?? this.businessId,
      lastPullAt: lastPullAt ?? this.lastPullAt,
      lastPushAt: lastPushAt ?? this.lastPushAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (lastPullAt.present) {
      map['last_pull_at'] = Variable<DateTime>(lastPullAt.value);
    }
    if (lastPushAt.present) {
      map['last_push_at'] = Variable<DateTime>(lastPushAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetaCompanion(')
          ..write('businessId: $businessId, ')
          ..write('lastPullAt: $lastPullAt, ')
          ..write('lastPushAt: $lastPushAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncLogsTable extends SyncLogs with TableInfo<$SyncLogsTable, SyncLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _operationIdMeta =
      const VerificationMeta('operationId');
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
      'operation_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
      'entity_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
      'action', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _errorMessageMeta =
      const VerificationMeta('errorMessage');
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
      'error_message', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        operationId,
        businessId,
        entityType,
        entityId,
        action,
        status,
        errorMessage,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_logs';
  @override
  VerificationContext validateIntegrity(Insertable<SyncLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('operation_id')) {
      context.handle(
          _operationIdMeta,
          operationId.isAcceptableOrUnknown(
              data['operation_id']!, _operationIdMeta));
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(_actionMeta,
          action.isAcceptableOrUnknown(data['action']!, _actionMeta));
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('error_message')) {
      context.handle(
          _errorMessageMeta,
          errorMessage.isAcceptableOrUnknown(
              data['error_message']!, _errorMessageMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      operationId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}operation_id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id'])!,
      action: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}action'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      errorMessage: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}error_message']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SyncLogsTable createAlias(String alias) {
    return $SyncLogsTable(attachedDatabase, alias);
  }
}

class SyncLog extends DataClass implements Insertable<SyncLog> {
  final String id;
  final String operationId;
  final String businessId;
  final String entityType;
  final String entityId;
  final String action;
  final String status;
  final String? errorMessage;
  final DateTime createdAt;
  const SyncLog(
      {required this.id,
      required this.operationId,
      required this.businessId,
      required this.entityType,
      required this.entityId,
      required this.action,
      required this.status,
      this.errorMessage,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['operation_id'] = Variable<String>(operationId);
    map['business_id'] = Variable<String>(businessId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['action'] = Variable<String>(action);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SyncLogsCompanion toCompanion(bool nullToAbsent) {
    return SyncLogsCompanion(
      id: Value(id),
      operationId: Value(operationId),
      businessId: Value(businessId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      action: Value(action),
      status: Value(status),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      createdAt: Value(createdAt),
    );
  }

  factory SyncLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncLog(
      id: serializer.fromJson<String>(json['id']),
      operationId: serializer.fromJson<String>(json['operationId']),
      businessId: serializer.fromJson<String>(json['businessId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      action: serializer.fromJson<String>(json['action']),
      status: serializer.fromJson<String>(json['status']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'operationId': serializer.toJson<String>(operationId),
      'businessId': serializer.toJson<String>(businessId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'action': serializer.toJson<String>(action),
      'status': serializer.toJson<String>(status),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SyncLog copyWith(
          {String? id,
          String? operationId,
          String? businessId,
          String? entityType,
          String? entityId,
          String? action,
          String? status,
          Value<String?> errorMessage = const Value.absent(),
          DateTime? createdAt}) =>
      SyncLog(
        id: id ?? this.id,
        operationId: operationId ?? this.operationId,
        businessId: businessId ?? this.businessId,
        entityType: entityType ?? this.entityType,
        entityId: entityId ?? this.entityId,
        action: action ?? this.action,
        status: status ?? this.status,
        errorMessage:
            errorMessage.present ? errorMessage.value : this.errorMessage,
        createdAt: createdAt ?? this.createdAt,
      );
  SyncLog copyWithCompanion(SyncLogsCompanion data) {
    return SyncLog(
      id: data.id.present ? data.id.value : this.id,
      operationId:
          data.operationId.present ? data.operationId.value : this.operationId,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      action: data.action.present ? data.action.value : this.action,
      status: data.status.present ? data.status.value : this.status,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncLog(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('businessId: $businessId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('action: $action, ')
          ..write('status: $status, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, operationId, businessId, entityType,
      entityId, action, status, errorMessage, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncLog &&
          other.id == this.id &&
          other.operationId == this.operationId &&
          other.businessId == this.businessId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.action == this.action &&
          other.status == this.status &&
          other.errorMessage == this.errorMessage &&
          other.createdAt == this.createdAt);
}

class SyncLogsCompanion extends UpdateCompanion<SyncLog> {
  final Value<String> id;
  final Value<String> operationId;
  final Value<String> businessId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> action;
  final Value<String> status;
  final Value<String?> errorMessage;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SyncLogsCompanion({
    this.id = const Value.absent(),
    this.operationId = const Value.absent(),
    this.businessId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.action = const Value.absent(),
    this.status = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncLogsCompanion.insert({
    required String id,
    required String operationId,
    required String businessId,
    required String entityType,
    required String entityId,
    required String action,
    required String status,
    this.errorMessage = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        operationId = Value(operationId),
        businessId = Value(businessId),
        entityType = Value(entityType),
        entityId = Value(entityId),
        action = Value(action),
        status = Value(status);
  static Insertable<SyncLog> custom({
    Expression<String>? id,
    Expression<String>? operationId,
    Expression<String>? businessId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? action,
    Expression<String>? status,
    Expression<String>? errorMessage,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (operationId != null) 'operation_id': operationId,
      if (businessId != null) 'business_id': businessId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (action != null) 'action': action,
      if (status != null) 'status': status,
      if (errorMessage != null) 'error_message': errorMessage,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncLogsCompanion copyWith(
      {Value<String>? id,
      Value<String>? operationId,
      Value<String>? businessId,
      Value<String>? entityType,
      Value<String>? entityId,
      Value<String>? action,
      Value<String>? status,
      Value<String?>? errorMessage,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return SyncLogsCompanion(
      id: id ?? this.id,
      operationId: operationId ?? this.operationId,
      businessId: businessId ?? this.businessId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      action: action ?? this.action,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncLogsCompanion(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('businessId: $businessId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('action: $action, ')
          ..write('status: $status, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncConflictsTable extends SyncConflicts
    with TableInfo<$SyncConflictsTable, SyncConflict> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncConflictsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _operationIdMeta =
      const VerificationMeta('operationId');
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
      'operation_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
      'entity_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _clientPayloadJsonMeta =
      const VerificationMeta('clientPayloadJson');
  @override
  late final GeneratedColumn<String> clientPayloadJson =
      GeneratedColumn<String>('client_payload_json', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _serverSnapshotJsonMeta =
      const VerificationMeta('serverSnapshotJson');
  @override
  late final GeneratedColumn<String> serverSnapshotJson =
      GeneratedColumn<String>('server_snapshot_json', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('OPEN'));
  static const VerificationMeta _resolutionMeta =
      const VerificationMeta('resolution');
  @override
  late final GeneratedColumn<String> resolution = GeneratedColumn<String>(
      'resolution', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _resolvedAtMeta =
      const VerificationMeta('resolvedAt');
  @override
  late final GeneratedColumn<DateTime> resolvedAt = GeneratedColumn<DateTime>(
      'resolved_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        operationId,
        businessId,
        entityType,
        entityId,
        clientPayloadJson,
        serverSnapshotJson,
        status,
        resolution,
        createdAt,
        resolvedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_conflicts';
  @override
  VerificationContext validateIntegrity(Insertable<SyncConflict> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('operation_id')) {
      context.handle(
          _operationIdMeta,
          operationId.isAcceptableOrUnknown(
              data['operation_id']!, _operationIdMeta));
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('client_payload_json')) {
      context.handle(
          _clientPayloadJsonMeta,
          clientPayloadJson.isAcceptableOrUnknown(
              data['client_payload_json']!, _clientPayloadJsonMeta));
    } else if (isInserting) {
      context.missing(_clientPayloadJsonMeta);
    }
    if (data.containsKey('server_snapshot_json')) {
      context.handle(
          _serverSnapshotJsonMeta,
          serverSnapshotJson.isAcceptableOrUnknown(
              data['server_snapshot_json']!, _serverSnapshotJsonMeta));
    } else if (isInserting) {
      context.missing(_serverSnapshotJsonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('resolution')) {
      context.handle(
          _resolutionMeta,
          resolution.isAcceptableOrUnknown(
              data['resolution']!, _resolutionMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('resolved_at')) {
      context.handle(
          _resolvedAtMeta,
          resolvedAt.isAcceptableOrUnknown(
              data['resolved_at']!, _resolvedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncConflict map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncConflict(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      operationId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}operation_id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id'])!,
      clientPayloadJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}client_payload_json'])!,
      serverSnapshotJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}server_snapshot_json'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      resolution: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}resolution']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      resolvedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}resolved_at']),
    );
  }

  @override
  $SyncConflictsTable createAlias(String alias) {
    return $SyncConflictsTable(attachedDatabase, alias);
  }
}

class SyncConflict extends DataClass implements Insertable<SyncConflict> {
  final String id;
  final String operationId;
  final String businessId;
  final String entityType;
  final String entityId;
  final String clientPayloadJson;
  final String serverSnapshotJson;
  final String status;
  final String? resolution;
  final DateTime createdAt;
  final DateTime? resolvedAt;
  const SyncConflict(
      {required this.id,
      required this.operationId,
      required this.businessId,
      required this.entityType,
      required this.entityId,
      required this.clientPayloadJson,
      required this.serverSnapshotJson,
      required this.status,
      this.resolution,
      required this.createdAt,
      this.resolvedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['operation_id'] = Variable<String>(operationId);
    map['business_id'] = Variable<String>(businessId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['client_payload_json'] = Variable<String>(clientPayloadJson);
    map['server_snapshot_json'] = Variable<String>(serverSnapshotJson);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || resolution != null) {
      map['resolution'] = Variable<String>(resolution);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || resolvedAt != null) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt);
    }
    return map;
  }

  SyncConflictsCompanion toCompanion(bool nullToAbsent) {
    return SyncConflictsCompanion(
      id: Value(id),
      operationId: Value(operationId),
      businessId: Value(businessId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      clientPayloadJson: Value(clientPayloadJson),
      serverSnapshotJson: Value(serverSnapshotJson),
      status: Value(status),
      resolution: resolution == null && nullToAbsent
          ? const Value.absent()
          : Value(resolution),
      createdAt: Value(createdAt),
      resolvedAt: resolvedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedAt),
    );
  }

  factory SyncConflict.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncConflict(
      id: serializer.fromJson<String>(json['id']),
      operationId: serializer.fromJson<String>(json['operationId']),
      businessId: serializer.fromJson<String>(json['businessId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      clientPayloadJson: serializer.fromJson<String>(json['clientPayloadJson']),
      serverSnapshotJson:
          serializer.fromJson<String>(json['serverSnapshotJson']),
      status: serializer.fromJson<String>(json['status']),
      resolution: serializer.fromJson<String?>(json['resolution']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      resolvedAt: serializer.fromJson<DateTime?>(json['resolvedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'operationId': serializer.toJson<String>(operationId),
      'businessId': serializer.toJson<String>(businessId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'clientPayloadJson': serializer.toJson<String>(clientPayloadJson),
      'serverSnapshotJson': serializer.toJson<String>(serverSnapshotJson),
      'status': serializer.toJson<String>(status),
      'resolution': serializer.toJson<String?>(resolution),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'resolvedAt': serializer.toJson<DateTime?>(resolvedAt),
    };
  }

  SyncConflict copyWith(
          {String? id,
          String? operationId,
          String? businessId,
          String? entityType,
          String? entityId,
          String? clientPayloadJson,
          String? serverSnapshotJson,
          String? status,
          Value<String?> resolution = const Value.absent(),
          DateTime? createdAt,
          Value<DateTime?> resolvedAt = const Value.absent()}) =>
      SyncConflict(
        id: id ?? this.id,
        operationId: operationId ?? this.operationId,
        businessId: businessId ?? this.businessId,
        entityType: entityType ?? this.entityType,
        entityId: entityId ?? this.entityId,
        clientPayloadJson: clientPayloadJson ?? this.clientPayloadJson,
        serverSnapshotJson: serverSnapshotJson ?? this.serverSnapshotJson,
        status: status ?? this.status,
        resolution: resolution.present ? resolution.value : this.resolution,
        createdAt: createdAt ?? this.createdAt,
        resolvedAt: resolvedAt.present ? resolvedAt.value : this.resolvedAt,
      );
  SyncConflict copyWithCompanion(SyncConflictsCompanion data) {
    return SyncConflict(
      id: data.id.present ? data.id.value : this.id,
      operationId:
          data.operationId.present ? data.operationId.value : this.operationId,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      clientPayloadJson: data.clientPayloadJson.present
          ? data.clientPayloadJson.value
          : this.clientPayloadJson,
      serverSnapshotJson: data.serverSnapshotJson.present
          ? data.serverSnapshotJson.value
          : this.serverSnapshotJson,
      status: data.status.present ? data.status.value : this.status,
      resolution:
          data.resolution.present ? data.resolution.value : this.resolution,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      resolvedAt:
          data.resolvedAt.present ? data.resolvedAt.value : this.resolvedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncConflict(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('businessId: $businessId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('clientPayloadJson: $clientPayloadJson, ')
          ..write('serverSnapshotJson: $serverSnapshotJson, ')
          ..write('status: $status, ')
          ..write('resolution: $resolution, ')
          ..write('createdAt: $createdAt, ')
          ..write('resolvedAt: $resolvedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      operationId,
      businessId,
      entityType,
      entityId,
      clientPayloadJson,
      serverSnapshotJson,
      status,
      resolution,
      createdAt,
      resolvedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncConflict &&
          other.id == this.id &&
          other.operationId == this.operationId &&
          other.businessId == this.businessId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.clientPayloadJson == this.clientPayloadJson &&
          other.serverSnapshotJson == this.serverSnapshotJson &&
          other.status == this.status &&
          other.resolution == this.resolution &&
          other.createdAt == this.createdAt &&
          other.resolvedAt == this.resolvedAt);
}

class SyncConflictsCompanion extends UpdateCompanion<SyncConflict> {
  final Value<String> id;
  final Value<String> operationId;
  final Value<String> businessId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> clientPayloadJson;
  final Value<String> serverSnapshotJson;
  final Value<String> status;
  final Value<String?> resolution;
  final Value<DateTime> createdAt;
  final Value<DateTime?> resolvedAt;
  final Value<int> rowid;
  const SyncConflictsCompanion({
    this.id = const Value.absent(),
    this.operationId = const Value.absent(),
    this.businessId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.clientPayloadJson = const Value.absent(),
    this.serverSnapshotJson = const Value.absent(),
    this.status = const Value.absent(),
    this.resolution = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.resolvedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncConflictsCompanion.insert({
    required String id,
    required String operationId,
    required String businessId,
    required String entityType,
    required String entityId,
    required String clientPayloadJson,
    required String serverSnapshotJson,
    this.status = const Value.absent(),
    this.resolution = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.resolvedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        operationId = Value(operationId),
        businessId = Value(businessId),
        entityType = Value(entityType),
        entityId = Value(entityId),
        clientPayloadJson = Value(clientPayloadJson),
        serverSnapshotJson = Value(serverSnapshotJson);
  static Insertable<SyncConflict> custom({
    Expression<String>? id,
    Expression<String>? operationId,
    Expression<String>? businessId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? clientPayloadJson,
    Expression<String>? serverSnapshotJson,
    Expression<String>? status,
    Expression<String>? resolution,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? resolvedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (operationId != null) 'operation_id': operationId,
      if (businessId != null) 'business_id': businessId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (clientPayloadJson != null) 'client_payload_json': clientPayloadJson,
      if (serverSnapshotJson != null)
        'server_snapshot_json': serverSnapshotJson,
      if (status != null) 'status': status,
      if (resolution != null) 'resolution': resolution,
      if (createdAt != null) 'created_at': createdAt,
      if (resolvedAt != null) 'resolved_at': resolvedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncConflictsCompanion copyWith(
      {Value<String>? id,
      Value<String>? operationId,
      Value<String>? businessId,
      Value<String>? entityType,
      Value<String>? entityId,
      Value<String>? clientPayloadJson,
      Value<String>? serverSnapshotJson,
      Value<String>? status,
      Value<String?>? resolution,
      Value<DateTime>? createdAt,
      Value<DateTime?>? resolvedAt,
      Value<int>? rowid}) {
    return SyncConflictsCompanion(
      id: id ?? this.id,
      operationId: operationId ?? this.operationId,
      businessId: businessId ?? this.businessId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      clientPayloadJson: clientPayloadJson ?? this.clientPayloadJson,
      serverSnapshotJson: serverSnapshotJson ?? this.serverSnapshotJson,
      status: status ?? this.status,
      resolution: resolution ?? this.resolution,
      createdAt: createdAt ?? this.createdAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (clientPayloadJson.present) {
      map['client_payload_json'] = Variable<String>(clientPayloadJson.value);
    }
    if (serverSnapshotJson.present) {
      map['server_snapshot_json'] = Variable<String>(serverSnapshotJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (resolution.present) {
      map['resolution'] = Variable<String>(resolution.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (resolvedAt.present) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncConflictsCompanion(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('businessId: $businessId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('clientPayloadJson: $clientPayloadJson, ')
          ..write('serverSnapshotJson: $serverSnapshotJson, ')
          ..write('status: $status, ')
          ..write('resolution: $resolution, ')
          ..write('createdAt: $createdAt, ')
          ..write('resolvedAt: $resolvedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeviceInformationTable extends DeviceInformation
    with TableInfo<$DeviceInformationTable, DeviceInformationData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeviceInformationTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deviceUuidMeta =
      const VerificationMeta('deviceUuid');
  @override
  late final GeneratedColumn<String> deviceUuid = GeneratedColumn<String>(
      'device_uuid', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _platformMeta =
      const VerificationMeta('platform');
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
      'platform', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('ANDROID'));
  static const VerificationMeta _appVersionMeta =
      const VerificationMeta('appVersion');
  @override
  late final GeneratedColumn<String> appVersion = GeneratedColumn<String>(
      'app_version', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('1.0.0'));
  static const VerificationMeta _lastHeartbeatAtMeta =
      const VerificationMeta('lastHeartbeatAt');
  @override
  late final GeneratedColumn<DateTime> lastHeartbeatAt =
      GeneratedColumn<DateTime>('last_heartbeat_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastSyncCursorMeta =
      const VerificationMeta('lastSyncCursor');
  @override
  late final GeneratedColumn<String> lastSyncCursor = GeneratedColumn<String>(
      'last_sync_cursor', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _registeredAtMeta =
      const VerificationMeta('registeredAt');
  @override
  late final GeneratedColumn<DateTime> registeredAt = GeneratedColumn<DateTime>(
      'registered_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        deviceUuid,
        platform,
        appVersion,
        lastHeartbeatAt,
        lastSyncCursor,
        registeredAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'device_information';
  @override
  VerificationContext validateIntegrity(
      Insertable<DeviceInformationData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('device_uuid')) {
      context.handle(
          _deviceUuidMeta,
          deviceUuid.isAcceptableOrUnknown(
              data['device_uuid']!, _deviceUuidMeta));
    } else if (isInserting) {
      context.missing(_deviceUuidMeta);
    }
    if (data.containsKey('platform')) {
      context.handle(_platformMeta,
          platform.isAcceptableOrUnknown(data['platform']!, _platformMeta));
    }
    if (data.containsKey('app_version')) {
      context.handle(
          _appVersionMeta,
          appVersion.isAcceptableOrUnknown(
              data['app_version']!, _appVersionMeta));
    }
    if (data.containsKey('last_heartbeat_at')) {
      context.handle(
          _lastHeartbeatAtMeta,
          lastHeartbeatAt.isAcceptableOrUnknown(
              data['last_heartbeat_at']!, _lastHeartbeatAtMeta));
    }
    if (data.containsKey('last_sync_cursor')) {
      context.handle(
          _lastSyncCursorMeta,
          lastSyncCursor.isAcceptableOrUnknown(
              data['last_sync_cursor']!, _lastSyncCursorMeta));
    }
    if (data.containsKey('registered_at')) {
      context.handle(
          _registeredAtMeta,
          registeredAt.isAcceptableOrUnknown(
              data['registered_at']!, _registeredAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deviceUuid};
  @override
  DeviceInformationData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeviceInformationData(
      deviceUuid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_uuid'])!,
      platform: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}platform'])!,
      appVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}app_version'])!,
      lastHeartbeatAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_heartbeat_at']),
      lastSyncCursor: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}last_sync_cursor']),
      registeredAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}registered_at'])!,
    );
  }

  @override
  $DeviceInformationTable createAlias(String alias) {
    return $DeviceInformationTable(attachedDatabase, alias);
  }
}

class DeviceInformationData extends DataClass
    implements Insertable<DeviceInformationData> {
  final String deviceUuid;
  final String platform;
  final String appVersion;
  final DateTime? lastHeartbeatAt;
  final String? lastSyncCursor;
  final DateTime registeredAt;
  const DeviceInformationData(
      {required this.deviceUuid,
      required this.platform,
      required this.appVersion,
      this.lastHeartbeatAt,
      this.lastSyncCursor,
      required this.registeredAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['device_uuid'] = Variable<String>(deviceUuid);
    map['platform'] = Variable<String>(platform);
    map['app_version'] = Variable<String>(appVersion);
    if (!nullToAbsent || lastHeartbeatAt != null) {
      map['last_heartbeat_at'] = Variable<DateTime>(lastHeartbeatAt);
    }
    if (!nullToAbsent || lastSyncCursor != null) {
      map['last_sync_cursor'] = Variable<String>(lastSyncCursor);
    }
    map['registered_at'] = Variable<DateTime>(registeredAt);
    return map;
  }

  DeviceInformationCompanion toCompanion(bool nullToAbsent) {
    return DeviceInformationCompanion(
      deviceUuid: Value(deviceUuid),
      platform: Value(platform),
      appVersion: Value(appVersion),
      lastHeartbeatAt: lastHeartbeatAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastHeartbeatAt),
      lastSyncCursor: lastSyncCursor == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncCursor),
      registeredAt: Value(registeredAt),
    );
  }

  factory DeviceInformationData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeviceInformationData(
      deviceUuid: serializer.fromJson<String>(json['deviceUuid']),
      platform: serializer.fromJson<String>(json['platform']),
      appVersion: serializer.fromJson<String>(json['appVersion']),
      lastHeartbeatAt: serializer.fromJson<DateTime?>(json['lastHeartbeatAt']),
      lastSyncCursor: serializer.fromJson<String?>(json['lastSyncCursor']),
      registeredAt: serializer.fromJson<DateTime>(json['registeredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deviceUuid': serializer.toJson<String>(deviceUuid),
      'platform': serializer.toJson<String>(platform),
      'appVersion': serializer.toJson<String>(appVersion),
      'lastHeartbeatAt': serializer.toJson<DateTime?>(lastHeartbeatAt),
      'lastSyncCursor': serializer.toJson<String?>(lastSyncCursor),
      'registeredAt': serializer.toJson<DateTime>(registeredAt),
    };
  }

  DeviceInformationData copyWith(
          {String? deviceUuid,
          String? platform,
          String? appVersion,
          Value<DateTime?> lastHeartbeatAt = const Value.absent(),
          Value<String?> lastSyncCursor = const Value.absent(),
          DateTime? registeredAt}) =>
      DeviceInformationData(
        deviceUuid: deviceUuid ?? this.deviceUuid,
        platform: platform ?? this.platform,
        appVersion: appVersion ?? this.appVersion,
        lastHeartbeatAt: lastHeartbeatAt.present
            ? lastHeartbeatAt.value
            : this.lastHeartbeatAt,
        lastSyncCursor:
            lastSyncCursor.present ? lastSyncCursor.value : this.lastSyncCursor,
        registeredAt: registeredAt ?? this.registeredAt,
      );
  DeviceInformationData copyWithCompanion(DeviceInformationCompanion data) {
    return DeviceInformationData(
      deviceUuid:
          data.deviceUuid.present ? data.deviceUuid.value : this.deviceUuid,
      platform: data.platform.present ? data.platform.value : this.platform,
      appVersion:
          data.appVersion.present ? data.appVersion.value : this.appVersion,
      lastHeartbeatAt: data.lastHeartbeatAt.present
          ? data.lastHeartbeatAt.value
          : this.lastHeartbeatAt,
      lastSyncCursor: data.lastSyncCursor.present
          ? data.lastSyncCursor.value
          : this.lastSyncCursor,
      registeredAt: data.registeredAt.present
          ? data.registeredAt.value
          : this.registeredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeviceInformationData(')
          ..write('deviceUuid: $deviceUuid, ')
          ..write('platform: $platform, ')
          ..write('appVersion: $appVersion, ')
          ..write('lastHeartbeatAt: $lastHeartbeatAt, ')
          ..write('lastSyncCursor: $lastSyncCursor, ')
          ..write('registeredAt: $registeredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(deviceUuid, platform, appVersion,
      lastHeartbeatAt, lastSyncCursor, registeredAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeviceInformationData &&
          other.deviceUuid == this.deviceUuid &&
          other.platform == this.platform &&
          other.appVersion == this.appVersion &&
          other.lastHeartbeatAt == this.lastHeartbeatAt &&
          other.lastSyncCursor == this.lastSyncCursor &&
          other.registeredAt == this.registeredAt);
}

class DeviceInformationCompanion
    extends UpdateCompanion<DeviceInformationData> {
  final Value<String> deviceUuid;
  final Value<String> platform;
  final Value<String> appVersion;
  final Value<DateTime?> lastHeartbeatAt;
  final Value<String?> lastSyncCursor;
  final Value<DateTime> registeredAt;
  final Value<int> rowid;
  const DeviceInformationCompanion({
    this.deviceUuid = const Value.absent(),
    this.platform = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.lastHeartbeatAt = const Value.absent(),
    this.lastSyncCursor = const Value.absent(),
    this.registeredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeviceInformationCompanion.insert({
    required String deviceUuid,
    this.platform = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.lastHeartbeatAt = const Value.absent(),
    this.lastSyncCursor = const Value.absent(),
    this.registeredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : deviceUuid = Value(deviceUuid);
  static Insertable<DeviceInformationData> custom({
    Expression<String>? deviceUuid,
    Expression<String>? platform,
    Expression<String>? appVersion,
    Expression<DateTime>? lastHeartbeatAt,
    Expression<String>? lastSyncCursor,
    Expression<DateTime>? registeredAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deviceUuid != null) 'device_uuid': deviceUuid,
      if (platform != null) 'platform': platform,
      if (appVersion != null) 'app_version': appVersion,
      if (lastHeartbeatAt != null) 'last_heartbeat_at': lastHeartbeatAt,
      if (lastSyncCursor != null) 'last_sync_cursor': lastSyncCursor,
      if (registeredAt != null) 'registered_at': registeredAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeviceInformationCompanion copyWith(
      {Value<String>? deviceUuid,
      Value<String>? platform,
      Value<String>? appVersion,
      Value<DateTime?>? lastHeartbeatAt,
      Value<String?>? lastSyncCursor,
      Value<DateTime>? registeredAt,
      Value<int>? rowid}) {
    return DeviceInformationCompanion(
      deviceUuid: deviceUuid ?? this.deviceUuid,
      platform: platform ?? this.platform,
      appVersion: appVersion ?? this.appVersion,
      lastHeartbeatAt: lastHeartbeatAt ?? this.lastHeartbeatAt,
      lastSyncCursor: lastSyncCursor ?? this.lastSyncCursor,
      registeredAt: registeredAt ?? this.registeredAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deviceUuid.present) {
      map['device_uuid'] = Variable<String>(deviceUuid.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (appVersion.present) {
      map['app_version'] = Variable<String>(appVersion.value);
    }
    if (lastHeartbeatAt.present) {
      map['last_heartbeat_at'] = Variable<DateTime>(lastHeartbeatAt.value);
    }
    if (lastSyncCursor.present) {
      map['last_sync_cursor'] = Variable<String>(lastSyncCursor.value);
    }
    if (registeredAt.present) {
      map['registered_at'] = Variable<DateTime>(registeredAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeviceInformationCompanion(')
          ..write('deviceUuid: $deviceUuid, ')
          ..write('platform: $platform, ')
          ..write('appVersion: $appVersion, ')
          ..write('lastHeartbeatAt: $lastHeartbeatAt, ')
          ..write('lastSyncCursor: $lastSyncCursor, ')
          ..write('registeredAt: $registeredAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalUsersTable localUsers = $LocalUsersTable(this);
  late final $LocalBusinessesTable localBusinesses =
      $LocalBusinessesTable(this);
  late final $LocalBusinessMembersTable localBusinessMembers =
      $LocalBusinessMembersTable(this);
  late final $LocalBusinessSettingsTable localBusinessSettings =
      $LocalBusinessSettingsTable(this);
  late final $LocalCustomersTable localCustomers = $LocalCustomersTable(this);
  late final $LocalCustomerAddressesTable localCustomerAddresses =
      $LocalCustomerAddressesTable(this);
  late final $LocalCategoriesTable localCategories =
      $LocalCategoriesTable(this);
  late final $LocalUnitsTable localUnits = $LocalUnitsTable(this);
  late final $LocalTaxRatesTable localTaxRates = $LocalTaxRatesTable(this);
  late final $LocalProductsTable localProducts = $LocalProductsTable(this);
  late final $LocalProductBarcodesTable localProductBarcodes =
      $LocalProductBarcodesTable(this);
  late final $LocalInvoicesTable localInvoices = $LocalInvoicesTable(this);
  late final $LocalInvoiceItemsTable localInvoiceItems =
      $LocalInvoiceItemsTable(this);
  late final $LocalInvoicePaymentsTable localInvoicePayments =
      $LocalInvoicePaymentsTable(this);
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  late final $SyncMetaTable syncMeta = $SyncMetaTable(this);
  late final $SyncLogsTable syncLogs = $SyncLogsTable(this);
  late final $SyncConflictsTable syncConflicts = $SyncConflictsTable(this);
  late final $DeviceInformationTable deviceInformation =
      $DeviceInformationTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        localUsers,
        localBusinesses,
        localBusinessMembers,
        localBusinessSettings,
        localCustomers,
        localCustomerAddresses,
        localCategories,
        localUnits,
        localTaxRates,
        localProducts,
        localProductBarcodes,
        localInvoices,
        localInvoiceItems,
        localInvoicePayments,
        syncOutbox,
        syncMeta,
        syncLogs,
        syncConflicts,
        deviceInformation
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('local_businesses',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('local_business_members', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('local_businesses',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('local_business_settings', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('local_customers',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('local_customer_addresses', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('local_products',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('local_product_barcodes', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('local_invoices',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('local_invoice_items', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('local_invoices',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('local_invoice_payments', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}

typedef $$LocalUsersTableCreateCompanionBuilder = LocalUsersCompanion Function({
  required String id,
  required String fullName,
  Value<String?> email,
  Value<String?> phone,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$LocalUsersTableUpdateCompanionBuilder = LocalUsersCompanion Function({
  Value<String> id,
  Value<String> fullName,
  Value<String?> email,
  Value<String?> phone,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$LocalUsersTableFilterComposer
    extends Composer<_$AppDatabase, $LocalUsersTable> {
  $$LocalUsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fullName => $composableBuilder(
      column: $table.fullName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalUsersTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalUsersTable> {
  $$LocalUsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fullName => $composableBuilder(
      column: $table.fullName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get localRevision => $composableBuilder(
      column: $table.localRevision,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalUsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalUsersTable> {
  $$LocalUsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalUsersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalUsersTable,
    LocalUser,
    $$LocalUsersTableFilterComposer,
    $$LocalUsersTableOrderingComposer,
    $$LocalUsersTableAnnotationComposer,
    $$LocalUsersTableCreateCompanionBuilder,
    $$LocalUsersTableUpdateCompanionBuilder,
    (LocalUser, BaseReferences<_$AppDatabase, $LocalUsersTable, LocalUser>),
    LocalUser,
    PrefetchHooks Function()> {
  $$LocalUsersTableTableManager(_$AppDatabase db, $LocalUsersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalUsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalUsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalUsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> fullName = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalUsersCompanion(
            id: id,
            fullName: fullName,
            email: email,
            phone: phone,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String fullName,
            Value<String?> email = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalUsersCompanion.insert(
            id: id,
            fullName: fullName,
            email: email,
            phone: phone,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalUsersTable, LocalUser>(table),
                    BaseReferences<_$AppDatabase, $LocalUsersTable, LocalUser>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalUsersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalUsersTable,
    LocalUser,
    $$LocalUsersTableFilterComposer,
    $$LocalUsersTableOrderingComposer,
    $$LocalUsersTableAnnotationComposer,
    $$LocalUsersTableCreateCompanionBuilder,
    $$LocalUsersTableUpdateCompanionBuilder,
    (LocalUser, BaseReferences<_$AppDatabase, $LocalUsersTable, LocalUser>),
    LocalUser,
    PrefetchHooks Function()>;
typedef $$LocalBusinessesTableCreateCompanionBuilder = LocalBusinessesCompanion
    Function({
  required String id,
  required String ownerId,
  required String name,
  Value<String> category,
  Value<bool> isGstEnabled,
  Value<String?> gstin,
  Value<String?> stateCode,
  Value<String> invoicePrefix,
  Value<String> registrationType,
  Value<String?> addressLine1,
  Value<String?> city,
  Value<String?> stateName,
  Value<String?> bankName,
  Value<String?> bankAccountNumber,
  Value<String?> bankIfsc,
  Value<String?> upiId,
  Value<String> role,
  Value<String> permissionsJson,
  Value<String?> reservedPrefix,
  Value<int> reservedNextSeq,
  Value<int> reservedEndSeq,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$LocalBusinessesTableUpdateCompanionBuilder = LocalBusinessesCompanion
    Function({
  Value<String> id,
  Value<String> ownerId,
  Value<String> name,
  Value<String> category,
  Value<bool> isGstEnabled,
  Value<String?> gstin,
  Value<String?> stateCode,
  Value<String> invoicePrefix,
  Value<String> registrationType,
  Value<String?> addressLine1,
  Value<String?> city,
  Value<String?> stateName,
  Value<String?> bankName,
  Value<String?> bankAccountNumber,
  Value<String?> bankIfsc,
  Value<String?> upiId,
  Value<String> role,
  Value<String> permissionsJson,
  Value<String?> reservedPrefix,
  Value<int> reservedNextSeq,
  Value<int> reservedEndSeq,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$LocalBusinessesTableReferences extends BaseReferences<
    _$AppDatabase, $LocalBusinessesTable, LocalBusinessesData> {
  $$LocalBusinessesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LocalBusinessMembersTable,
      List<LocalBusinessMember>> _localBusinessMembersRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.localBusinessMembers,
          aliasName:
              'local_businesses__id__local_business_members__business_id');

  $$LocalBusinessMembersTableProcessedTableManager
      get localBusinessMembersRefs {
    final manager = $$LocalBusinessMembersTableTableManager(
            $_db, $_db.localBusinessMembers)
        .filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_localBusinessMembersRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$LocalBusinessSettingsTable,
      List<LocalBusinessSetting>> _localBusinessSettingsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.localBusinessSettings,
          aliasName:
              'local_businesses__id__local_business_settings__business_id');

  $$LocalBusinessSettingsTableProcessedTableManager
      get localBusinessSettingsRefs {
    final manager = $$LocalBusinessSettingsTableTableManager(
            $_db, $_db.localBusinessSettings)
        .filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_localBusinessSettingsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$LocalBusinessesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalBusinessesTable> {
  $$LocalBusinessesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerId => $composableBuilder(
      column: $table.ownerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isGstEnabled => $composableBuilder(
      column: $table.isGstEnabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gstin => $composableBuilder(
      column: $table.gstin, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stateCode => $composableBuilder(
      column: $table.stateCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get invoicePrefix => $composableBuilder(
      column: $table.invoicePrefix, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get registrationType => $composableBuilder(
      column: $table.registrationType,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get addressLine1 => $composableBuilder(
      column: $table.addressLine1, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stateName => $composableBuilder(
      column: $table.stateName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankName => $composableBuilder(
      column: $table.bankName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankAccountNumber => $composableBuilder(
      column: $table.bankAccountNumber,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankIfsc => $composableBuilder(
      column: $table.bankIfsc, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get upiId => $composableBuilder(
      column: $table.upiId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get permissionsJson => $composableBuilder(
      column: $table.permissionsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reservedPrefix => $composableBuilder(
      column: $table.reservedPrefix,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reservedNextSeq => $composableBuilder(
      column: $table.reservedNextSeq,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reservedEndSeq => $composableBuilder(
      column: $table.reservedEndSeq,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> localBusinessMembersRefs(
      Expression<bool> Function($$LocalBusinessMembersTableFilterComposer f)
          f) {
    final $$LocalBusinessMembersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.localBusinessMembers,
        getReferencedColumn: (t) => t.businessId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalBusinessMembersTableFilterComposer(
              $db: $db,
              $table: $db.localBusinessMembers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> localBusinessSettingsRefs(
      Expression<bool> Function($$LocalBusinessSettingsTableFilterComposer f)
          f) {
    final $$LocalBusinessSettingsTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.localBusinessSettings,
            getReferencedColumn: (t) => t.businessId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$LocalBusinessSettingsTableFilterComposer(
                  $db: $db,
                  $table: $db.localBusinessSettings,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$LocalBusinessesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalBusinessesTable> {
  $$LocalBusinessesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerId => $composableBuilder(
      column: $table.ownerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isGstEnabled => $composableBuilder(
      column: $table.isGstEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gstin => $composableBuilder(
      column: $table.gstin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stateCode => $composableBuilder(
      column: $table.stateCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get invoicePrefix => $composableBuilder(
      column: $table.invoicePrefix,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get registrationType => $composableBuilder(
      column: $table.registrationType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get addressLine1 => $composableBuilder(
      column: $table.addressLine1,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stateName => $composableBuilder(
      column: $table.stateName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankName => $composableBuilder(
      column: $table.bankName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankAccountNumber => $composableBuilder(
      column: $table.bankAccountNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankIfsc => $composableBuilder(
      column: $table.bankIfsc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get upiId => $composableBuilder(
      column: $table.upiId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get permissionsJson => $composableBuilder(
      column: $table.permissionsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reservedPrefix => $composableBuilder(
      column: $table.reservedPrefix,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reservedNextSeq => $composableBuilder(
      column: $table.reservedNextSeq,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reservedEndSeq => $composableBuilder(
      column: $table.reservedEndSeq,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get localRevision => $composableBuilder(
      column: $table.localRevision,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalBusinessesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalBusinessesTable> {
  $$LocalBusinessesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<bool> get isGstEnabled => $composableBuilder(
      column: $table.isGstEnabled, builder: (column) => column);

  GeneratedColumn<String> get gstin =>
      $composableBuilder(column: $table.gstin, builder: (column) => column);

  GeneratedColumn<String> get stateCode =>
      $composableBuilder(column: $table.stateCode, builder: (column) => column);

  GeneratedColumn<String> get invoicePrefix => $composableBuilder(
      column: $table.invoicePrefix, builder: (column) => column);

  GeneratedColumn<String> get registrationType => $composableBuilder(
      column: $table.registrationType, builder: (column) => column);

  GeneratedColumn<String> get addressLine1 => $composableBuilder(
      column: $table.addressLine1, builder: (column) => column);

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get stateName =>
      $composableBuilder(column: $table.stateName, builder: (column) => column);

  GeneratedColumn<String> get bankName =>
      $composableBuilder(column: $table.bankName, builder: (column) => column);

  GeneratedColumn<String> get bankAccountNumber => $composableBuilder(
      column: $table.bankAccountNumber, builder: (column) => column);

  GeneratedColumn<String> get bankIfsc =>
      $composableBuilder(column: $table.bankIfsc, builder: (column) => column);

  GeneratedColumn<String> get upiId =>
      $composableBuilder(column: $table.upiId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get permissionsJson => $composableBuilder(
      column: $table.permissionsJson, builder: (column) => column);

  GeneratedColumn<String> get reservedPrefix => $composableBuilder(
      column: $table.reservedPrefix, builder: (column) => column);

  GeneratedColumn<int> get reservedNextSeq => $composableBuilder(
      column: $table.reservedNextSeq, builder: (column) => column);

  GeneratedColumn<int> get reservedEndSeq => $composableBuilder(
      column: $table.reservedEndSeq, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> localBusinessMembersRefs<T extends Object>(
      Expression<T> Function($$LocalBusinessMembersTableAnnotationComposer a)
          f) {
    final $$LocalBusinessMembersTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.localBusinessMembers,
            getReferencedColumn: (t) => t.businessId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$LocalBusinessMembersTableAnnotationComposer(
                  $db: $db,
                  $table: $db.localBusinessMembers,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> localBusinessSettingsRefs<T extends Object>(
      Expression<T> Function($$LocalBusinessSettingsTableAnnotationComposer a)
          f) {
    final $$LocalBusinessSettingsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.localBusinessSettings,
            getReferencedColumn: (t) => t.businessId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$LocalBusinessSettingsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.localBusinessSettings,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$LocalBusinessesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalBusinessesTable,
    LocalBusinessesData,
    $$LocalBusinessesTableFilterComposer,
    $$LocalBusinessesTableOrderingComposer,
    $$LocalBusinessesTableAnnotationComposer,
    $$LocalBusinessesTableCreateCompanionBuilder,
    $$LocalBusinessesTableUpdateCompanionBuilder,
    (LocalBusinessesData, $$LocalBusinessesTableReferences),
    LocalBusinessesData,
    PrefetchHooks Function(
        {bool localBusinessMembersRefs, bool localBusinessSettingsRefs})> {
  $$LocalBusinessesTableTableManager(
      _$AppDatabase db, $LocalBusinessesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalBusinessesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalBusinessesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalBusinessesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> ownerId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<bool> isGstEnabled = const Value.absent(),
            Value<String?> gstin = const Value.absent(),
            Value<String?> stateCode = const Value.absent(),
            Value<String> invoicePrefix = const Value.absent(),
            Value<String> registrationType = const Value.absent(),
            Value<String?> addressLine1 = const Value.absent(),
            Value<String?> city = const Value.absent(),
            Value<String?> stateName = const Value.absent(),
            Value<String?> bankName = const Value.absent(),
            Value<String?> bankAccountNumber = const Value.absent(),
            Value<String?> bankIfsc = const Value.absent(),
            Value<String?> upiId = const Value.absent(),
            Value<String> role = const Value.absent(),
            Value<String> permissionsJson = const Value.absent(),
            Value<String?> reservedPrefix = const Value.absent(),
            Value<int> reservedNextSeq = const Value.absent(),
            Value<int> reservedEndSeq = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalBusinessesCompanion(
            id: id,
            ownerId: ownerId,
            name: name,
            category: category,
            isGstEnabled: isGstEnabled,
            gstin: gstin,
            stateCode: stateCode,
            invoicePrefix: invoicePrefix,
            registrationType: registrationType,
            addressLine1: addressLine1,
            city: city,
            stateName: stateName,
            bankName: bankName,
            bankAccountNumber: bankAccountNumber,
            bankIfsc: bankIfsc,
            upiId: upiId,
            role: role,
            permissionsJson: permissionsJson,
            reservedPrefix: reservedPrefix,
            reservedNextSeq: reservedNextSeq,
            reservedEndSeq: reservedEndSeq,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String ownerId,
            required String name,
            Value<String> category = const Value.absent(),
            Value<bool> isGstEnabled = const Value.absent(),
            Value<String?> gstin = const Value.absent(),
            Value<String?> stateCode = const Value.absent(),
            Value<String> invoicePrefix = const Value.absent(),
            Value<String> registrationType = const Value.absent(),
            Value<String?> addressLine1 = const Value.absent(),
            Value<String?> city = const Value.absent(),
            Value<String?> stateName = const Value.absent(),
            Value<String?> bankName = const Value.absent(),
            Value<String?> bankAccountNumber = const Value.absent(),
            Value<String?> bankIfsc = const Value.absent(),
            Value<String?> upiId = const Value.absent(),
            Value<String> role = const Value.absent(),
            Value<String> permissionsJson = const Value.absent(),
            Value<String?> reservedPrefix = const Value.absent(),
            Value<int> reservedNextSeq = const Value.absent(),
            Value<int> reservedEndSeq = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalBusinessesCompanion.insert(
            id: id,
            ownerId: ownerId,
            name: name,
            category: category,
            isGstEnabled: isGstEnabled,
            gstin: gstin,
            stateCode: stateCode,
            invoicePrefix: invoicePrefix,
            registrationType: registrationType,
            addressLine1: addressLine1,
            city: city,
            stateName: stateName,
            bankName: bankName,
            bankAccountNumber: bankAccountNumber,
            bankIfsc: bankIfsc,
            upiId: upiId,
            role: role,
            permissionsJson: permissionsJson,
            reservedPrefix: reservedPrefix,
            reservedNextSeq: reservedNextSeq,
            reservedEndSeq: reservedEndSeq,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalBusinessesTable, LocalBusinessesData>(
                        table),
                    $$LocalBusinessesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {localBusinessMembersRefs = false,
              localBusinessSettingsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (localBusinessMembersRefs) db.localBusinessMembers,
                if (localBusinessSettingsRefs) db.localBusinessSettings
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (localBusinessMembersRefs)
                    await $_getPrefetchedDataByColumns<
                            LocalBusinessesData,
                            $LocalBusinessesTable,
                            LocalBusinessMember,
                            $LocalBusinessMembersTable>(
                        currentTable: table,
                        referencedTable: $$LocalBusinessesTableReferences
                            ._localBusinessMembersRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$LocalBusinessesTableReferences(db, table, p0)
                                .localBusinessMembersRefs,
                        currentColumn: 'id',
                        referencedColumn: 'business_id',
                        typedResults: items),
                  if (localBusinessSettingsRefs)
                    await $_getPrefetchedDataByColumns<
                            LocalBusinessesData,
                            $LocalBusinessesTable,
                            LocalBusinessSetting,
                            $LocalBusinessSettingsTable>(
                        currentTable: table,
                        referencedTable: $$LocalBusinessesTableReferences
                            ._localBusinessSettingsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$LocalBusinessesTableReferences(db, table, p0)
                                .localBusinessSettingsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'business_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$LocalBusinessesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalBusinessesTable,
    LocalBusinessesData,
    $$LocalBusinessesTableFilterComposer,
    $$LocalBusinessesTableOrderingComposer,
    $$LocalBusinessesTableAnnotationComposer,
    $$LocalBusinessesTableCreateCompanionBuilder,
    $$LocalBusinessesTableUpdateCompanionBuilder,
    (LocalBusinessesData, $$LocalBusinessesTableReferences),
    LocalBusinessesData,
    PrefetchHooks Function(
        {bool localBusinessMembersRefs, bool localBusinessSettingsRefs})>;
typedef $$LocalBusinessMembersTableCreateCompanionBuilder
    = LocalBusinessMembersCompanion Function({
  required String id,
  required String businessId,
  required String userId,
  Value<String> role,
  Value<String> permissionsJson,
  Value<bool> isActive,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$LocalBusinessMembersTableUpdateCompanionBuilder
    = LocalBusinessMembersCompanion Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> userId,
  Value<String> role,
  Value<String> permissionsJson,
  Value<bool> isActive,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$LocalBusinessMembersTableReferences extends BaseReferences<
    _$AppDatabase, $LocalBusinessMembersTable, LocalBusinessMember> {
  $$LocalBusinessMembersTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $LocalBusinessesTable _businessIdTable(_$AppDatabase db) => db
      .localBusinesses
      .createAlias('local_business_members__business_id__local_businesses__id');

  $$LocalBusinessesTableProcessedTableManager get businessId {
    final $_column = $_itemColumn<String>('business_id')!;

    final manager =
        $$LocalBusinessesTableTableManager($_db, $_db.localBusinesses)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_businessIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$LocalBusinessMembersTableFilterComposer
    extends Composer<_$AppDatabase, $LocalBusinessMembersTable> {
  $$LocalBusinessMembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get permissionsJson => $composableBuilder(
      column: $table.permissionsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$LocalBusinessesTableFilterComposer get businessId {
    final $$LocalBusinessesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.businessId,
        referencedTable: $db.localBusinesses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalBusinessesTableFilterComposer(
              $db: $db,
              $table: $db.localBusinesses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalBusinessMembersTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalBusinessMembersTable> {
  $$LocalBusinessMembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get permissionsJson => $composableBuilder(
      column: $table.permissionsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get localRevision => $composableBuilder(
      column: $table.localRevision,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$LocalBusinessesTableOrderingComposer get businessId {
    final $$LocalBusinessesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.businessId,
        referencedTable: $db.localBusinesses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalBusinessesTableOrderingComposer(
              $db: $db,
              $table: $db.localBusinesses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalBusinessMembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalBusinessMembersTable> {
  $$LocalBusinessMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get permissionsJson => $composableBuilder(
      column: $table.permissionsJson, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$LocalBusinessesTableAnnotationComposer get businessId {
    final $$LocalBusinessesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.businessId,
        referencedTable: $db.localBusinesses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalBusinessesTableAnnotationComposer(
              $db: $db,
              $table: $db.localBusinesses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalBusinessMembersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalBusinessMembersTable,
    LocalBusinessMember,
    $$LocalBusinessMembersTableFilterComposer,
    $$LocalBusinessMembersTableOrderingComposer,
    $$LocalBusinessMembersTableAnnotationComposer,
    $$LocalBusinessMembersTableCreateCompanionBuilder,
    $$LocalBusinessMembersTableUpdateCompanionBuilder,
    (LocalBusinessMember, $$LocalBusinessMembersTableReferences),
    LocalBusinessMember,
    PrefetchHooks Function({bool businessId})> {
  $$LocalBusinessMembersTableTableManager(
      _$AppDatabase db, $LocalBusinessMembersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalBusinessMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalBusinessMembersTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalBusinessMembersTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> role = const Value.absent(),
            Value<String> permissionsJson = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalBusinessMembersCompanion(
            id: id,
            businessId: businessId,
            userId: userId,
            role: role,
            permissionsJson: permissionsJson,
            isActive: isActive,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String userId,
            Value<String> role = const Value.absent(),
            Value<String> permissionsJson = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalBusinessMembersCompanion.insert(
            id: id,
            businessId: businessId,
            userId: userId,
            role: role,
            permissionsJson: permissionsJson,
            isActive: isActive,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalBusinessMembersTable,
                        LocalBusinessMember>(table),
                    $$LocalBusinessMembersTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({businessId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (businessId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.businessId,
                    referencedTable: $$LocalBusinessMembersTableReferences
                        ._businessIdTable(db),
                    referencedColumn: $$LocalBusinessMembersTableReferences
                        ._businessIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$LocalBusinessMembersTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $LocalBusinessMembersTable,
        LocalBusinessMember,
        $$LocalBusinessMembersTableFilterComposer,
        $$LocalBusinessMembersTableOrderingComposer,
        $$LocalBusinessMembersTableAnnotationComposer,
        $$LocalBusinessMembersTableCreateCompanionBuilder,
        $$LocalBusinessMembersTableUpdateCompanionBuilder,
        (LocalBusinessMember, $$LocalBusinessMembersTableReferences),
        LocalBusinessMember,
        PrefetchHooks Function({bool businessId})>;
typedef $$LocalBusinessSettingsTableCreateCompanionBuilder
    = LocalBusinessSettingsCompanion Function({
  required String businessId,
  Value<String> invoicePrefix,
  Value<String> quotationPrefix,
  Value<String> receiptPrefix,
  Value<String> financialYear,
  Value<String?> defaultTemplateId,
  Value<String> currencySymbol,
  Value<bool> enableInventory,
  Value<bool> enableRoundOff,
  Value<String?> bankName,
  Value<String?> bankAccountNumber,
  Value<String?> bankIfsc,
  Value<String?> upiId,
  Value<String?> defaultTerms,
  Value<String?> defaultNotes,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$LocalBusinessSettingsTableUpdateCompanionBuilder
    = LocalBusinessSettingsCompanion Function({
  Value<String> businessId,
  Value<String> invoicePrefix,
  Value<String> quotationPrefix,
  Value<String> receiptPrefix,
  Value<String> financialYear,
  Value<String?> defaultTemplateId,
  Value<String> currencySymbol,
  Value<bool> enableInventory,
  Value<bool> enableRoundOff,
  Value<String?> bankName,
  Value<String?> bankAccountNumber,
  Value<String?> bankIfsc,
  Value<String?> upiId,
  Value<String?> defaultTerms,
  Value<String?> defaultNotes,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$LocalBusinessSettingsTableReferences extends BaseReferences<
    _$AppDatabase, $LocalBusinessSettingsTable, LocalBusinessSetting> {
  $$LocalBusinessSettingsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $LocalBusinessesTable _businessIdTable(_$AppDatabase db) =>
      db.localBusinesses.createAlias(
          'local_business_settings__business_id__local_businesses__id');

  $$LocalBusinessesTableProcessedTableManager get businessId {
    final $_column = $_itemColumn<String>('business_id')!;

    final manager =
        $$LocalBusinessesTableTableManager($_db, $_db.localBusinesses)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_businessIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$LocalBusinessSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalBusinessSettingsTable> {
  $$LocalBusinessSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get invoicePrefix => $composableBuilder(
      column: $table.invoicePrefix, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get quotationPrefix => $composableBuilder(
      column: $table.quotationPrefix,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get receiptPrefix => $composableBuilder(
      column: $table.receiptPrefix, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get financialYear => $composableBuilder(
      column: $table.financialYear, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get defaultTemplateId => $composableBuilder(
      column: $table.defaultTemplateId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currencySymbol => $composableBuilder(
      column: $table.currencySymbol,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get enableInventory => $composableBuilder(
      column: $table.enableInventory,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get enableRoundOff => $composableBuilder(
      column: $table.enableRoundOff,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankName => $composableBuilder(
      column: $table.bankName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankAccountNumber => $composableBuilder(
      column: $table.bankAccountNumber,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankIfsc => $composableBuilder(
      column: $table.bankIfsc, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get upiId => $composableBuilder(
      column: $table.upiId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get defaultTerms => $composableBuilder(
      column: $table.defaultTerms, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get defaultNotes => $composableBuilder(
      column: $table.defaultNotes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$LocalBusinessesTableFilterComposer get businessId {
    final $$LocalBusinessesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.businessId,
        referencedTable: $db.localBusinesses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalBusinessesTableFilterComposer(
              $db: $db,
              $table: $db.localBusinesses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalBusinessSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalBusinessSettingsTable> {
  $$LocalBusinessSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get invoicePrefix => $composableBuilder(
      column: $table.invoicePrefix,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get quotationPrefix => $composableBuilder(
      column: $table.quotationPrefix,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get receiptPrefix => $composableBuilder(
      column: $table.receiptPrefix,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get financialYear => $composableBuilder(
      column: $table.financialYear,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get defaultTemplateId => $composableBuilder(
      column: $table.defaultTemplateId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currencySymbol => $composableBuilder(
      column: $table.currencySymbol,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enableInventory => $composableBuilder(
      column: $table.enableInventory,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enableRoundOff => $composableBuilder(
      column: $table.enableRoundOff,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankName => $composableBuilder(
      column: $table.bankName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankAccountNumber => $composableBuilder(
      column: $table.bankAccountNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankIfsc => $composableBuilder(
      column: $table.bankIfsc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get upiId => $composableBuilder(
      column: $table.upiId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get defaultTerms => $composableBuilder(
      column: $table.defaultTerms,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get defaultNotes => $composableBuilder(
      column: $table.defaultNotes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get localRevision => $composableBuilder(
      column: $table.localRevision,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$LocalBusinessesTableOrderingComposer get businessId {
    final $$LocalBusinessesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.businessId,
        referencedTable: $db.localBusinesses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalBusinessesTableOrderingComposer(
              $db: $db,
              $table: $db.localBusinesses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalBusinessSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalBusinessSettingsTable> {
  $$LocalBusinessSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get invoicePrefix => $composableBuilder(
      column: $table.invoicePrefix, builder: (column) => column);

  GeneratedColumn<String> get quotationPrefix => $composableBuilder(
      column: $table.quotationPrefix, builder: (column) => column);

  GeneratedColumn<String> get receiptPrefix => $composableBuilder(
      column: $table.receiptPrefix, builder: (column) => column);

  GeneratedColumn<String> get financialYear => $composableBuilder(
      column: $table.financialYear, builder: (column) => column);

  GeneratedColumn<String> get defaultTemplateId => $composableBuilder(
      column: $table.defaultTemplateId, builder: (column) => column);

  GeneratedColumn<String> get currencySymbol => $composableBuilder(
      column: $table.currencySymbol, builder: (column) => column);

  GeneratedColumn<bool> get enableInventory => $composableBuilder(
      column: $table.enableInventory, builder: (column) => column);

  GeneratedColumn<bool> get enableRoundOff => $composableBuilder(
      column: $table.enableRoundOff, builder: (column) => column);

  GeneratedColumn<String> get bankName =>
      $composableBuilder(column: $table.bankName, builder: (column) => column);

  GeneratedColumn<String> get bankAccountNumber => $composableBuilder(
      column: $table.bankAccountNumber, builder: (column) => column);

  GeneratedColumn<String> get bankIfsc =>
      $composableBuilder(column: $table.bankIfsc, builder: (column) => column);

  GeneratedColumn<String> get upiId =>
      $composableBuilder(column: $table.upiId, builder: (column) => column);

  GeneratedColumn<String> get defaultTerms => $composableBuilder(
      column: $table.defaultTerms, builder: (column) => column);

  GeneratedColumn<String> get defaultNotes => $composableBuilder(
      column: $table.defaultNotes, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$LocalBusinessesTableAnnotationComposer get businessId {
    final $$LocalBusinessesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.businessId,
        referencedTable: $db.localBusinesses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalBusinessesTableAnnotationComposer(
              $db: $db,
              $table: $db.localBusinesses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalBusinessSettingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalBusinessSettingsTable,
    LocalBusinessSetting,
    $$LocalBusinessSettingsTableFilterComposer,
    $$LocalBusinessSettingsTableOrderingComposer,
    $$LocalBusinessSettingsTableAnnotationComposer,
    $$LocalBusinessSettingsTableCreateCompanionBuilder,
    $$LocalBusinessSettingsTableUpdateCompanionBuilder,
    (LocalBusinessSetting, $$LocalBusinessSettingsTableReferences),
    LocalBusinessSetting,
    PrefetchHooks Function({bool businessId})> {
  $$LocalBusinessSettingsTableTableManager(
      _$AppDatabase db, $LocalBusinessSettingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalBusinessSettingsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalBusinessSettingsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalBusinessSettingsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> businessId = const Value.absent(),
            Value<String> invoicePrefix = const Value.absent(),
            Value<String> quotationPrefix = const Value.absent(),
            Value<String> receiptPrefix = const Value.absent(),
            Value<String> financialYear = const Value.absent(),
            Value<String?> defaultTemplateId = const Value.absent(),
            Value<String> currencySymbol = const Value.absent(),
            Value<bool> enableInventory = const Value.absent(),
            Value<bool> enableRoundOff = const Value.absent(),
            Value<String?> bankName = const Value.absent(),
            Value<String?> bankAccountNumber = const Value.absent(),
            Value<String?> bankIfsc = const Value.absent(),
            Value<String?> upiId = const Value.absent(),
            Value<String?> defaultTerms = const Value.absent(),
            Value<String?> defaultNotes = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalBusinessSettingsCompanion(
            businessId: businessId,
            invoicePrefix: invoicePrefix,
            quotationPrefix: quotationPrefix,
            receiptPrefix: receiptPrefix,
            financialYear: financialYear,
            defaultTemplateId: defaultTemplateId,
            currencySymbol: currencySymbol,
            enableInventory: enableInventory,
            enableRoundOff: enableRoundOff,
            bankName: bankName,
            bankAccountNumber: bankAccountNumber,
            bankIfsc: bankIfsc,
            upiId: upiId,
            defaultTerms: defaultTerms,
            defaultNotes: defaultNotes,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String businessId,
            Value<String> invoicePrefix = const Value.absent(),
            Value<String> quotationPrefix = const Value.absent(),
            Value<String> receiptPrefix = const Value.absent(),
            Value<String> financialYear = const Value.absent(),
            Value<String?> defaultTemplateId = const Value.absent(),
            Value<String> currencySymbol = const Value.absent(),
            Value<bool> enableInventory = const Value.absent(),
            Value<bool> enableRoundOff = const Value.absent(),
            Value<String?> bankName = const Value.absent(),
            Value<String?> bankAccountNumber = const Value.absent(),
            Value<String?> bankIfsc = const Value.absent(),
            Value<String?> upiId = const Value.absent(),
            Value<String?> defaultTerms = const Value.absent(),
            Value<String?> defaultNotes = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalBusinessSettingsCompanion.insert(
            businessId: businessId,
            invoicePrefix: invoicePrefix,
            quotationPrefix: quotationPrefix,
            receiptPrefix: receiptPrefix,
            financialYear: financialYear,
            defaultTemplateId: defaultTemplateId,
            currencySymbol: currencySymbol,
            enableInventory: enableInventory,
            enableRoundOff: enableRoundOff,
            bankName: bankName,
            bankAccountNumber: bankAccountNumber,
            bankIfsc: bankIfsc,
            upiId: upiId,
            defaultTerms: defaultTerms,
            defaultNotes: defaultNotes,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalBusinessSettingsTable,
                        LocalBusinessSetting>(table),
                    $$LocalBusinessSettingsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({businessId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (businessId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.businessId,
                    referencedTable: $$LocalBusinessSettingsTableReferences
                        ._businessIdTable(db),
                    referencedColumn: $$LocalBusinessSettingsTableReferences
                        ._businessIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$LocalBusinessSettingsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $LocalBusinessSettingsTable,
        LocalBusinessSetting,
        $$LocalBusinessSettingsTableFilterComposer,
        $$LocalBusinessSettingsTableOrderingComposer,
        $$LocalBusinessSettingsTableAnnotationComposer,
        $$LocalBusinessSettingsTableCreateCompanionBuilder,
        $$LocalBusinessSettingsTableUpdateCompanionBuilder,
        (LocalBusinessSetting, $$LocalBusinessSettingsTableReferences),
        LocalBusinessSetting,
        PrefetchHooks Function({bool businessId})>;
typedef $$LocalCustomersTableCreateCompanionBuilder = LocalCustomersCompanion
    Function({
  required String id,
  required String businessId,
  required String name,
  Value<String> customerType,
  Value<String?> companyName,
  Value<String?> phone,
  Value<String?> email,
  Value<String?> gstin,
  Value<String?> pan,
  Value<int> openingBalancePaise,
  Value<int> currentBalancePaise,
  Value<int?> creditLimitPaise,
  Value<String?> notes,
  Value<String?> billingAddressJson,
  Value<String?> shippingAddressJson,
  Value<String?> city,
  Value<String?> stateName,
  Value<String?> stateCode,
  Value<bool> isActive,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$LocalCustomersTableUpdateCompanionBuilder = LocalCustomersCompanion
    Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> name,
  Value<String> customerType,
  Value<String?> companyName,
  Value<String?> phone,
  Value<String?> email,
  Value<String?> gstin,
  Value<String?> pan,
  Value<int> openingBalancePaise,
  Value<int> currentBalancePaise,
  Value<int?> creditLimitPaise,
  Value<String?> notes,
  Value<String?> billingAddressJson,
  Value<String?> shippingAddressJson,
  Value<String?> city,
  Value<String?> stateName,
  Value<String?> stateCode,
  Value<bool> isActive,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$LocalCustomersTableReferences
    extends BaseReferences<_$AppDatabase, $LocalCustomersTable, LocalCustomer> {
  $$LocalCustomersTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LocalCustomerAddressesTable,
      List<LocalCustomerAddressesData>> _localCustomerAddressesRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.localCustomerAddresses,
          aliasName:
              'local_customers__id__local_customer_addresses__customer_id');

  $$LocalCustomerAddressesTableProcessedTableManager
      get localCustomerAddressesRefs {
    final manager = $$LocalCustomerAddressesTableTableManager(
            $_db, $_db.localCustomerAddresses)
        .filter((f) => f.customerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_localCustomerAddressesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$LocalCustomersTableFilterComposer
    extends Composer<_$AppDatabase, $LocalCustomersTable> {
  $$LocalCustomersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerType => $composableBuilder(
      column: $table.customerType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get companyName => $composableBuilder(
      column: $table.companyName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gstin => $composableBuilder(
      column: $table.gstin, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pan => $composableBuilder(
      column: $table.pan, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get openingBalancePaise => $composableBuilder(
      column: $table.openingBalancePaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get currentBalancePaise => $composableBuilder(
      column: $table.currentBalancePaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creditLimitPaise => $composableBuilder(
      column: $table.creditLimitPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get billingAddressJson => $composableBuilder(
      column: $table.billingAddressJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get shippingAddressJson => $composableBuilder(
      column: $table.shippingAddressJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stateName => $composableBuilder(
      column: $table.stateName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stateCode => $composableBuilder(
      column: $table.stateCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> localCustomerAddressesRefs(
      Expression<bool> Function($$LocalCustomerAddressesTableFilterComposer f)
          f) {
    final $$LocalCustomerAddressesTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.localCustomerAddresses,
            getReferencedColumn: (t) => t.customerId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$LocalCustomerAddressesTableFilterComposer(
                  $db: $db,
                  $table: $db.localCustomerAddresses,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$LocalCustomersTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalCustomersTable> {
  $$LocalCustomersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerType => $composableBuilder(
      column: $table.customerType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get companyName => $composableBuilder(
      column: $table.companyName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gstin => $composableBuilder(
      column: $table.gstin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pan => $composableBuilder(
      column: $table.pan, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get openingBalancePaise => $composableBuilder(
      column: $table.openingBalancePaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get currentBalancePaise => $composableBuilder(
      column: $table.currentBalancePaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creditLimitPaise => $composableBuilder(
      column: $table.creditLimitPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get billingAddressJson => $composableBuilder(
      column: $table.billingAddressJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get shippingAddressJson => $composableBuilder(
      column: $table.shippingAddressJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stateName => $composableBuilder(
      column: $table.stateName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stateCode => $composableBuilder(
      column: $table.stateCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get localRevision => $composableBuilder(
      column: $table.localRevision,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalCustomersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalCustomersTable> {
  $$LocalCustomersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get customerType => $composableBuilder(
      column: $table.customerType, builder: (column) => column);

  GeneratedColumn<String> get companyName => $composableBuilder(
      column: $table.companyName, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get gstin =>
      $composableBuilder(column: $table.gstin, builder: (column) => column);

  GeneratedColumn<String> get pan =>
      $composableBuilder(column: $table.pan, builder: (column) => column);

  GeneratedColumn<int> get openingBalancePaise => $composableBuilder(
      column: $table.openingBalancePaise, builder: (column) => column);

  GeneratedColumn<int> get currentBalancePaise => $composableBuilder(
      column: $table.currentBalancePaise, builder: (column) => column);

  GeneratedColumn<int> get creditLimitPaise => $composableBuilder(
      column: $table.creditLimitPaise, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get billingAddressJson => $composableBuilder(
      column: $table.billingAddressJson, builder: (column) => column);

  GeneratedColumn<String> get shippingAddressJson => $composableBuilder(
      column: $table.shippingAddressJson, builder: (column) => column);

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get stateName =>
      $composableBuilder(column: $table.stateName, builder: (column) => column);

  GeneratedColumn<String> get stateCode =>
      $composableBuilder(column: $table.stateCode, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> localCustomerAddressesRefs<T extends Object>(
      Expression<T> Function($$LocalCustomerAddressesTableAnnotationComposer a)
          f) {
    final $$LocalCustomerAddressesTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.localCustomerAddresses,
            getReferencedColumn: (t) => t.customerId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$LocalCustomerAddressesTableAnnotationComposer(
                  $db: $db,
                  $table: $db.localCustomerAddresses,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$LocalCustomersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalCustomersTable,
    LocalCustomer,
    $$LocalCustomersTableFilterComposer,
    $$LocalCustomersTableOrderingComposer,
    $$LocalCustomersTableAnnotationComposer,
    $$LocalCustomersTableCreateCompanionBuilder,
    $$LocalCustomersTableUpdateCompanionBuilder,
    (LocalCustomer, $$LocalCustomersTableReferences),
    LocalCustomer,
    PrefetchHooks Function({bool localCustomerAddressesRefs})> {
  $$LocalCustomersTableTableManager(
      _$AppDatabase db, $LocalCustomersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalCustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalCustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalCustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> customerType = const Value.absent(),
            Value<String?> companyName = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> gstin = const Value.absent(),
            Value<String?> pan = const Value.absent(),
            Value<int> openingBalancePaise = const Value.absent(),
            Value<int> currentBalancePaise = const Value.absent(),
            Value<int?> creditLimitPaise = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> billingAddressJson = const Value.absent(),
            Value<String?> shippingAddressJson = const Value.absent(),
            Value<String?> city = const Value.absent(),
            Value<String?> stateName = const Value.absent(),
            Value<String?> stateCode = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalCustomersCompanion(
            id: id,
            businessId: businessId,
            name: name,
            customerType: customerType,
            companyName: companyName,
            phone: phone,
            email: email,
            gstin: gstin,
            pan: pan,
            openingBalancePaise: openingBalancePaise,
            currentBalancePaise: currentBalancePaise,
            creditLimitPaise: creditLimitPaise,
            notes: notes,
            billingAddressJson: billingAddressJson,
            shippingAddressJson: shippingAddressJson,
            city: city,
            stateName: stateName,
            stateCode: stateCode,
            isActive: isActive,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String name,
            Value<String> customerType = const Value.absent(),
            Value<String?> companyName = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> gstin = const Value.absent(),
            Value<String?> pan = const Value.absent(),
            Value<int> openingBalancePaise = const Value.absent(),
            Value<int> currentBalancePaise = const Value.absent(),
            Value<int?> creditLimitPaise = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> billingAddressJson = const Value.absent(),
            Value<String?> shippingAddressJson = const Value.absent(),
            Value<String?> city = const Value.absent(),
            Value<String?> stateName = const Value.absent(),
            Value<String?> stateCode = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalCustomersCompanion.insert(
            id: id,
            businessId: businessId,
            name: name,
            customerType: customerType,
            companyName: companyName,
            phone: phone,
            email: email,
            gstin: gstin,
            pan: pan,
            openingBalancePaise: openingBalancePaise,
            currentBalancePaise: currentBalancePaise,
            creditLimitPaise: creditLimitPaise,
            notes: notes,
            billingAddressJson: billingAddressJson,
            shippingAddressJson: shippingAddressJson,
            city: city,
            stateName: stateName,
            stateCode: stateCode,
            isActive: isActive,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalCustomersTable, LocalCustomer>(table),
                    $$LocalCustomersTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({localCustomerAddressesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (localCustomerAddressesRefs) db.localCustomerAddresses
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (localCustomerAddressesRefs)
                    await $_getPrefetchedDataByColumns<
                            LocalCustomer,
                            $LocalCustomersTable,
                            LocalCustomerAddressesData,
                            $LocalCustomerAddressesTable>(
                        currentTable: table,
                        referencedTable: $$LocalCustomersTableReferences
                            ._localCustomerAddressesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$LocalCustomersTableReferences(db, table, p0)
                                .localCustomerAddressesRefs,
                        currentColumn: 'id',
                        referencedColumn: 'customer_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$LocalCustomersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalCustomersTable,
    LocalCustomer,
    $$LocalCustomersTableFilterComposer,
    $$LocalCustomersTableOrderingComposer,
    $$LocalCustomersTableAnnotationComposer,
    $$LocalCustomersTableCreateCompanionBuilder,
    $$LocalCustomersTableUpdateCompanionBuilder,
    (LocalCustomer, $$LocalCustomersTableReferences),
    LocalCustomer,
    PrefetchHooks Function({bool localCustomerAddressesRefs})>;
typedef $$LocalCustomerAddressesTableCreateCompanionBuilder
    = LocalCustomerAddressesCompanion Function({
  required String id,
  required String businessId,
  required String customerId,
  Value<String> addressType,
  Value<String?> label,
  required String line1,
  Value<String?> line2,
  Value<String?> city,
  Value<String?> stateName,
  Value<String?> stateCode,
  Value<String?> pincode,
  Value<String> country,
  Value<bool> isDefault,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$LocalCustomerAddressesTableUpdateCompanionBuilder
    = LocalCustomerAddressesCompanion Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> customerId,
  Value<String> addressType,
  Value<String?> label,
  Value<String> line1,
  Value<String?> line2,
  Value<String?> city,
  Value<String?> stateName,
  Value<String?> stateCode,
  Value<String?> pincode,
  Value<String> country,
  Value<bool> isDefault,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$LocalCustomerAddressesTableReferences extends BaseReferences<
    _$AppDatabase, $LocalCustomerAddressesTable, LocalCustomerAddressesData> {
  $$LocalCustomerAddressesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $LocalCustomersTable _customerIdTable(_$AppDatabase db) =>
      db.localCustomers.createAlias(
          'local_customer_addresses__customer_id__local_customers__id');

  $$LocalCustomersTableProcessedTableManager get customerId {
    final $_column = $_itemColumn<String>('customer_id')!;

    final manager = $$LocalCustomersTableTableManager($_db, $_db.localCustomers)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$LocalCustomerAddressesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalCustomerAddressesTable> {
  $$LocalCustomerAddressesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get addressType => $composableBuilder(
      column: $table.addressType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get label => $composableBuilder(
      column: $table.label, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get line1 => $composableBuilder(
      column: $table.line1, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get line2 => $composableBuilder(
      column: $table.line2, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stateName => $composableBuilder(
      column: $table.stateName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stateCode => $composableBuilder(
      column: $table.stateCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pincode => $composableBuilder(
      column: $table.pincode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get country => $composableBuilder(
      column: $table.country, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDefault => $composableBuilder(
      column: $table.isDefault, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  $$LocalCustomersTableFilterComposer get customerId {
    final $$LocalCustomersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.customerId,
        referencedTable: $db.localCustomers,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalCustomersTableFilterComposer(
              $db: $db,
              $table: $db.localCustomers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalCustomerAddressesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalCustomerAddressesTable> {
  $$LocalCustomerAddressesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get addressType => $composableBuilder(
      column: $table.addressType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get label => $composableBuilder(
      column: $table.label, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get line1 => $composableBuilder(
      column: $table.line1, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get line2 => $composableBuilder(
      column: $table.line2, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stateName => $composableBuilder(
      column: $table.stateName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stateCode => $composableBuilder(
      column: $table.stateCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pincode => $composableBuilder(
      column: $table.pincode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get country => $composableBuilder(
      column: $table.country, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDefault => $composableBuilder(
      column: $table.isDefault, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get localRevision => $composableBuilder(
      column: $table.localRevision,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  $$LocalCustomersTableOrderingComposer get customerId {
    final $$LocalCustomersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.customerId,
        referencedTable: $db.localCustomers,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalCustomersTableOrderingComposer(
              $db: $db,
              $table: $db.localCustomers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalCustomerAddressesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalCustomerAddressesTable> {
  $$LocalCustomerAddressesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get addressType => $composableBuilder(
      column: $table.addressType, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get line1 =>
      $composableBuilder(column: $table.line1, builder: (column) => column);

  GeneratedColumn<String> get line2 =>
      $composableBuilder(column: $table.line2, builder: (column) => column);

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get stateName =>
      $composableBuilder(column: $table.stateName, builder: (column) => column);

  GeneratedColumn<String> get stateCode =>
      $composableBuilder(column: $table.stateCode, builder: (column) => column);

  GeneratedColumn<String> get pincode =>
      $composableBuilder(column: $table.pincode, builder: (column) => column);

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$LocalCustomersTableAnnotationComposer get customerId {
    final $$LocalCustomersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.customerId,
        referencedTable: $db.localCustomers,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalCustomersTableAnnotationComposer(
              $db: $db,
              $table: $db.localCustomers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalCustomerAddressesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalCustomerAddressesTable,
    LocalCustomerAddressesData,
    $$LocalCustomerAddressesTableFilterComposer,
    $$LocalCustomerAddressesTableOrderingComposer,
    $$LocalCustomerAddressesTableAnnotationComposer,
    $$LocalCustomerAddressesTableCreateCompanionBuilder,
    $$LocalCustomerAddressesTableUpdateCompanionBuilder,
    (LocalCustomerAddressesData, $$LocalCustomerAddressesTableReferences),
    LocalCustomerAddressesData,
    PrefetchHooks Function({bool customerId})> {
  $$LocalCustomerAddressesTableTableManager(
      _$AppDatabase db, $LocalCustomerAddressesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalCustomerAddressesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalCustomerAddressesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalCustomerAddressesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> customerId = const Value.absent(),
            Value<String> addressType = const Value.absent(),
            Value<String?> label = const Value.absent(),
            Value<String> line1 = const Value.absent(),
            Value<String?> line2 = const Value.absent(),
            Value<String?> city = const Value.absent(),
            Value<String?> stateName = const Value.absent(),
            Value<String?> stateCode = const Value.absent(),
            Value<String?> pincode = const Value.absent(),
            Value<String> country = const Value.absent(),
            Value<bool> isDefault = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalCustomerAddressesCompanion(
            id: id,
            businessId: businessId,
            customerId: customerId,
            addressType: addressType,
            label: label,
            line1: line1,
            line2: line2,
            city: city,
            stateName: stateName,
            stateCode: stateCode,
            pincode: pincode,
            country: country,
            isDefault: isDefault,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String customerId,
            Value<String> addressType = const Value.absent(),
            Value<String?> label = const Value.absent(),
            required String line1,
            Value<String?> line2 = const Value.absent(),
            Value<String?> city = const Value.absent(),
            Value<String?> stateName = const Value.absent(),
            Value<String?> stateCode = const Value.absent(),
            Value<String?> pincode = const Value.absent(),
            Value<String> country = const Value.absent(),
            Value<bool> isDefault = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalCustomerAddressesCompanion.insert(
            id: id,
            businessId: businessId,
            customerId: customerId,
            addressType: addressType,
            label: label,
            line1: line1,
            line2: line2,
            city: city,
            stateName: stateName,
            stateCode: stateCode,
            pincode: pincode,
            country: country,
            isDefault: isDefault,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalCustomerAddressesTable,
                        LocalCustomerAddressesData>(table),
                    $$LocalCustomerAddressesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({customerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (customerId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.customerId,
                    referencedTable: $$LocalCustomerAddressesTableReferences
                        ._customerIdTable(db),
                    referencedColumn: $$LocalCustomerAddressesTableReferences
                        ._customerIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$LocalCustomerAddressesTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $LocalCustomerAddressesTable,
        LocalCustomerAddressesData,
        $$LocalCustomerAddressesTableFilterComposer,
        $$LocalCustomerAddressesTableOrderingComposer,
        $$LocalCustomerAddressesTableAnnotationComposer,
        $$LocalCustomerAddressesTableCreateCompanionBuilder,
        $$LocalCustomerAddressesTableUpdateCompanionBuilder,
        (LocalCustomerAddressesData, $$LocalCustomerAddressesTableReferences),
        LocalCustomerAddressesData,
        PrefetchHooks Function({bool customerId})>;
typedef $$LocalCategoriesTableCreateCompanionBuilder = LocalCategoriesCompanion
    Function({
  required String id,
  required String businessId,
  required String name,
  Value<String?> description,
  Value<String?> parentId,
  Value<bool> isActive,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$LocalCategoriesTableUpdateCompanionBuilder = LocalCategoriesCompanion
    Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> name,
  Value<String?> description,
  Value<String?> parentId,
  Value<bool> isActive,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$LocalCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalCategoriesTable> {
  $$LocalCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get parentId => $composableBuilder(
      column: $table.parentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalCategoriesTable> {
  $$LocalCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get parentId => $composableBuilder(
      column: $table.parentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get localRevision => $composableBuilder(
      column: $table.localRevision,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalCategoriesTable> {
  $$LocalCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$LocalCategoriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalCategoriesTable,
    LocalCategory,
    $$LocalCategoriesTableFilterComposer,
    $$LocalCategoriesTableOrderingComposer,
    $$LocalCategoriesTableAnnotationComposer,
    $$LocalCategoriesTableCreateCompanionBuilder,
    $$LocalCategoriesTableUpdateCompanionBuilder,
    (
      LocalCategory,
      BaseReferences<_$AppDatabase, $LocalCategoriesTable, LocalCategory>
    ),
    LocalCategory,
    PrefetchHooks Function()> {
  $$LocalCategoriesTableTableManager(
      _$AppDatabase db, $LocalCategoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalCategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> description = const Value.absent(),
            Value<String?> parentId = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalCategoriesCompanion(
            id: id,
            businessId: businessId,
            name: name,
            description: description,
            parentId: parentId,
            isActive: isActive,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String name,
            Value<String?> description = const Value.absent(),
            Value<String?> parentId = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalCategoriesCompanion.insert(
            id: id,
            businessId: businessId,
            name: name,
            description: description,
            parentId: parentId,
            isActive: isActive,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalCategoriesTable, LocalCategory>(table),
                    BaseReferences<_$AppDatabase, $LocalCategoriesTable,
                        LocalCategory>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalCategoriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalCategoriesTable,
    LocalCategory,
    $$LocalCategoriesTableFilterComposer,
    $$LocalCategoriesTableOrderingComposer,
    $$LocalCategoriesTableAnnotationComposer,
    $$LocalCategoriesTableCreateCompanionBuilder,
    $$LocalCategoriesTableUpdateCompanionBuilder,
    (
      LocalCategory,
      BaseReferences<_$AppDatabase, $LocalCategoriesTable, LocalCategory>
    ),
    LocalCategory,
    PrefetchHooks Function()>;
typedef $$LocalUnitsTableCreateCompanionBuilder = LocalUnitsCompanion Function({
  required String id,
  Value<String?> businessId,
  required String code,
  required String name,
  Value<bool> isSystem,
  Value<bool> isActive,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$LocalUnitsTableUpdateCompanionBuilder = LocalUnitsCompanion Function({
  Value<String> id,
  Value<String?> businessId,
  Value<String> code,
  Value<String> name,
  Value<bool> isSystem,
  Value<bool> isActive,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$LocalUnitsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalUnitsTable> {
  $$LocalUnitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSystem => $composableBuilder(
      column: $table.isSystem, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalUnitsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalUnitsTable> {
  $$LocalUnitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSystem => $composableBuilder(
      column: $table.isSystem, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get localRevision => $composableBuilder(
      column: $table.localRevision,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalUnitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalUnitsTable> {
  $$LocalUnitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isSystem =>
      $composableBuilder(column: $table.isSystem, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$LocalUnitsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalUnitsTable,
    LocalUnit,
    $$LocalUnitsTableFilterComposer,
    $$LocalUnitsTableOrderingComposer,
    $$LocalUnitsTableAnnotationComposer,
    $$LocalUnitsTableCreateCompanionBuilder,
    $$LocalUnitsTableUpdateCompanionBuilder,
    (LocalUnit, BaseReferences<_$AppDatabase, $LocalUnitsTable, LocalUnit>),
    LocalUnit,
    PrefetchHooks Function()> {
  $$LocalUnitsTableTableManager(_$AppDatabase db, $LocalUnitsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalUnitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalUnitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalUnitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> businessId = const Value.absent(),
            Value<String> code = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<bool> isSystem = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalUnitsCompanion(
            id: id,
            businessId: businessId,
            code: code,
            name: name,
            isSystem: isSystem,
            isActive: isActive,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> businessId = const Value.absent(),
            required String code,
            required String name,
            Value<bool> isSystem = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalUnitsCompanion.insert(
            id: id,
            businessId: businessId,
            code: code,
            name: name,
            isSystem: isSystem,
            isActive: isActive,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalUnitsTable, LocalUnit>(table),
                    BaseReferences<_$AppDatabase, $LocalUnitsTable, LocalUnit>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalUnitsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalUnitsTable,
    LocalUnit,
    $$LocalUnitsTableFilterComposer,
    $$LocalUnitsTableOrderingComposer,
    $$LocalUnitsTableAnnotationComposer,
    $$LocalUnitsTableCreateCompanionBuilder,
    $$LocalUnitsTableUpdateCompanionBuilder,
    (LocalUnit, BaseReferences<_$AppDatabase, $LocalUnitsTable, LocalUnit>),
    LocalUnit,
    PrefetchHooks Function()>;
typedef $$LocalTaxRatesTableCreateCompanionBuilder = LocalTaxRatesCompanion
    Function({
  required String id,
  Value<String?> businessId,
  required String name,
  required int rateBps,
  required int cgstBps,
  required int sgstBps,
  required int igstBps,
  Value<int> cessBps,
  Value<bool> isExempt,
  Value<bool> isNonGst,
  Value<int> rowid,
});
typedef $$LocalTaxRatesTableUpdateCompanionBuilder = LocalTaxRatesCompanion
    Function({
  Value<String> id,
  Value<String?> businessId,
  Value<String> name,
  Value<int> rateBps,
  Value<int> cgstBps,
  Value<int> sgstBps,
  Value<int> igstBps,
  Value<int> cessBps,
  Value<bool> isExempt,
  Value<bool> isNonGst,
  Value<int> rowid,
});

class $$LocalTaxRatesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalTaxRatesTable> {
  $$LocalTaxRatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get rateBps => $composableBuilder(
      column: $table.rateBps, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cgstBps => $composableBuilder(
      column: $table.cgstBps, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sgstBps => $composableBuilder(
      column: $table.sgstBps, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get igstBps => $composableBuilder(
      column: $table.igstBps, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cessBps => $composableBuilder(
      column: $table.cessBps, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isExempt => $composableBuilder(
      column: $table.isExempt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isNonGst => $composableBuilder(
      column: $table.isNonGst, builder: (column) => ColumnFilters(column));
}

class $$LocalTaxRatesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalTaxRatesTable> {
  $$LocalTaxRatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get rateBps => $composableBuilder(
      column: $table.rateBps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cgstBps => $composableBuilder(
      column: $table.cgstBps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sgstBps => $composableBuilder(
      column: $table.sgstBps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get igstBps => $composableBuilder(
      column: $table.igstBps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cessBps => $composableBuilder(
      column: $table.cessBps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isExempt => $composableBuilder(
      column: $table.isExempt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isNonGst => $composableBuilder(
      column: $table.isNonGst, builder: (column) => ColumnOrderings(column));
}

class $$LocalTaxRatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalTaxRatesTable> {
  $$LocalTaxRatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get rateBps =>
      $composableBuilder(column: $table.rateBps, builder: (column) => column);

  GeneratedColumn<int> get cgstBps =>
      $composableBuilder(column: $table.cgstBps, builder: (column) => column);

  GeneratedColumn<int> get sgstBps =>
      $composableBuilder(column: $table.sgstBps, builder: (column) => column);

  GeneratedColumn<int> get igstBps =>
      $composableBuilder(column: $table.igstBps, builder: (column) => column);

  GeneratedColumn<int> get cessBps =>
      $composableBuilder(column: $table.cessBps, builder: (column) => column);

  GeneratedColumn<bool> get isExempt =>
      $composableBuilder(column: $table.isExempt, builder: (column) => column);

  GeneratedColumn<bool> get isNonGst =>
      $composableBuilder(column: $table.isNonGst, builder: (column) => column);
}

class $$LocalTaxRatesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalTaxRatesTable,
    LocalTaxRate,
    $$LocalTaxRatesTableFilterComposer,
    $$LocalTaxRatesTableOrderingComposer,
    $$LocalTaxRatesTableAnnotationComposer,
    $$LocalTaxRatesTableCreateCompanionBuilder,
    $$LocalTaxRatesTableUpdateCompanionBuilder,
    (
      LocalTaxRate,
      BaseReferences<_$AppDatabase, $LocalTaxRatesTable, LocalTaxRate>
    ),
    LocalTaxRate,
    PrefetchHooks Function()> {
  $$LocalTaxRatesTableTableManager(_$AppDatabase db, $LocalTaxRatesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalTaxRatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalTaxRatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalTaxRatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> businessId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> rateBps = const Value.absent(),
            Value<int> cgstBps = const Value.absent(),
            Value<int> sgstBps = const Value.absent(),
            Value<int> igstBps = const Value.absent(),
            Value<int> cessBps = const Value.absent(),
            Value<bool> isExempt = const Value.absent(),
            Value<bool> isNonGst = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalTaxRatesCompanion(
            id: id,
            businessId: businessId,
            name: name,
            rateBps: rateBps,
            cgstBps: cgstBps,
            sgstBps: sgstBps,
            igstBps: igstBps,
            cessBps: cessBps,
            isExempt: isExempt,
            isNonGst: isNonGst,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> businessId = const Value.absent(),
            required String name,
            required int rateBps,
            required int cgstBps,
            required int sgstBps,
            required int igstBps,
            Value<int> cessBps = const Value.absent(),
            Value<bool> isExempt = const Value.absent(),
            Value<bool> isNonGst = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalTaxRatesCompanion.insert(
            id: id,
            businessId: businessId,
            name: name,
            rateBps: rateBps,
            cgstBps: cgstBps,
            sgstBps: sgstBps,
            igstBps: igstBps,
            cessBps: cessBps,
            isExempt: isExempt,
            isNonGst: isNonGst,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalTaxRatesTable, LocalTaxRate>(table),
                    BaseReferences<_$AppDatabase, $LocalTaxRatesTable,
                        LocalTaxRate>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalTaxRatesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalTaxRatesTable,
    LocalTaxRate,
    $$LocalTaxRatesTableFilterComposer,
    $$LocalTaxRatesTableOrderingComposer,
    $$LocalTaxRatesTableAnnotationComposer,
    $$LocalTaxRatesTableCreateCompanionBuilder,
    $$LocalTaxRatesTableUpdateCompanionBuilder,
    (
      LocalTaxRate,
      BaseReferences<_$AppDatabase, $LocalTaxRatesTable, LocalTaxRate>
    ),
    LocalTaxRate,
    PrefetchHooks Function()>;
typedef $$LocalProductsTableCreateCompanionBuilder = LocalProductsCompanion
    Function({
  required String id,
  required String businessId,
  Value<String?> categoryId,
  Value<String?> unitId,
  Value<String?> taxRateId,
  Value<String> itemType,
  required String name,
  Value<String?> description,
  Value<String?> sku,
  Value<String?> hsnSac,
  Value<String?> imageUrl,
  Value<int> purchasePricePaise,
  Value<int> sellingPricePaise,
  Value<int?> mrpPaise,
  Value<int> discountBps,
  Value<int> gstRateBps,
  Value<bool> isTaxInclusive,
  Value<bool> trackInventory,
  Value<double> stockQty,
  Value<double> minStockAlert,
  Value<bool> isActive,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$LocalProductsTableUpdateCompanionBuilder = LocalProductsCompanion
    Function({
  Value<String> id,
  Value<String> businessId,
  Value<String?> categoryId,
  Value<String?> unitId,
  Value<String?> taxRateId,
  Value<String> itemType,
  Value<String> name,
  Value<String?> description,
  Value<String?> sku,
  Value<String?> hsnSac,
  Value<String?> imageUrl,
  Value<int> purchasePricePaise,
  Value<int> sellingPricePaise,
  Value<int?> mrpPaise,
  Value<int> discountBps,
  Value<int> gstRateBps,
  Value<bool> isTaxInclusive,
  Value<bool> trackInventory,
  Value<double> stockQty,
  Value<double> minStockAlert,
  Value<bool> isActive,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$LocalProductsTableReferences
    extends BaseReferences<_$AppDatabase, $LocalProductsTable, LocalProduct> {
  $$LocalProductsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LocalProductBarcodesTable,
      List<LocalProductBarcode>> _localProductBarcodesRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.localProductBarcodes,
          aliasName: 'local_products__id__local_product_barcodes__product_id');

  $$LocalProductBarcodesTableProcessedTableManager
      get localProductBarcodesRefs {
    final manager = $$LocalProductBarcodesTableTableManager(
            $_db, $_db.localProductBarcodes)
        .filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_localProductBarcodesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$LocalProductsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalProductsTable> {
  $$LocalProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unitId => $composableBuilder(
      column: $table.unitId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxRateId => $composableBuilder(
      column: $table.taxRateId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get itemType => $composableBuilder(
      column: $table.itemType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sku => $composableBuilder(
      column: $table.sku, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hsnSac => $composableBuilder(
      column: $table.hsnSac, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get imageUrl => $composableBuilder(
      column: $table.imageUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get purchasePricePaise => $composableBuilder(
      column: $table.purchasePricePaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sellingPricePaise => $composableBuilder(
      column: $table.sellingPricePaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get mrpPaise => $composableBuilder(
      column: $table.mrpPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get discountBps => $composableBuilder(
      column: $table.discountBps, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get gstRateBps => $composableBuilder(
      column: $table.gstRateBps, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isTaxInclusive => $composableBuilder(
      column: $table.isTaxInclusive,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get trackInventory => $composableBuilder(
      column: $table.trackInventory,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get stockQty => $composableBuilder(
      column: $table.stockQty, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get minStockAlert => $composableBuilder(
      column: $table.minStockAlert, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> localProductBarcodesRefs(
      Expression<bool> Function($$LocalProductBarcodesTableFilterComposer f)
          f) {
    final $$LocalProductBarcodesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.localProductBarcodes,
        getReferencedColumn: (t) => t.productId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalProductBarcodesTableFilterComposer(
              $db: $db,
              $table: $db.localProductBarcodes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$LocalProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalProductsTable> {
  $$LocalProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unitId => $composableBuilder(
      column: $table.unitId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxRateId => $composableBuilder(
      column: $table.taxRateId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemType => $composableBuilder(
      column: $table.itemType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sku => $composableBuilder(
      column: $table.sku, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hsnSac => $composableBuilder(
      column: $table.hsnSac, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get imageUrl => $composableBuilder(
      column: $table.imageUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get purchasePricePaise => $composableBuilder(
      column: $table.purchasePricePaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sellingPricePaise => $composableBuilder(
      column: $table.sellingPricePaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get mrpPaise => $composableBuilder(
      column: $table.mrpPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get discountBps => $composableBuilder(
      column: $table.discountBps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get gstRateBps => $composableBuilder(
      column: $table.gstRateBps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isTaxInclusive => $composableBuilder(
      column: $table.isTaxInclusive,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get trackInventory => $composableBuilder(
      column: $table.trackInventory,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get stockQty => $composableBuilder(
      column: $table.stockQty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get minStockAlert => $composableBuilder(
      column: $table.minStockAlert,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get localRevision => $composableBuilder(
      column: $table.localRevision,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalProductsTable> {
  $$LocalProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<String> get taxRateId =>
      $composableBuilder(column: $table.taxRateId, builder: (column) => column);

  GeneratedColumn<String> get itemType =>
      $composableBuilder(column: $table.itemType, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get sku =>
      $composableBuilder(column: $table.sku, builder: (column) => column);

  GeneratedColumn<String> get hsnSac =>
      $composableBuilder(column: $table.hsnSac, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<int> get purchasePricePaise => $composableBuilder(
      column: $table.purchasePricePaise, builder: (column) => column);

  GeneratedColumn<int> get sellingPricePaise => $composableBuilder(
      column: $table.sellingPricePaise, builder: (column) => column);

  GeneratedColumn<int> get mrpPaise =>
      $composableBuilder(column: $table.mrpPaise, builder: (column) => column);

  GeneratedColumn<int> get discountBps => $composableBuilder(
      column: $table.discountBps, builder: (column) => column);

  GeneratedColumn<int> get gstRateBps => $composableBuilder(
      column: $table.gstRateBps, builder: (column) => column);

  GeneratedColumn<bool> get isTaxInclusive => $composableBuilder(
      column: $table.isTaxInclusive, builder: (column) => column);

  GeneratedColumn<bool> get trackInventory => $composableBuilder(
      column: $table.trackInventory, builder: (column) => column);

  GeneratedColumn<double> get stockQty =>
      $composableBuilder(column: $table.stockQty, builder: (column) => column);

  GeneratedColumn<double> get minStockAlert => $composableBuilder(
      column: $table.minStockAlert, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> localProductBarcodesRefs<T extends Object>(
      Expression<T> Function($$LocalProductBarcodesTableAnnotationComposer a)
          f) {
    final $$LocalProductBarcodesTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.localProductBarcodes,
            getReferencedColumn: (t) => t.productId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$LocalProductBarcodesTableAnnotationComposer(
                  $db: $db,
                  $table: $db.localProductBarcodes,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$LocalProductsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalProductsTable,
    LocalProduct,
    $$LocalProductsTableFilterComposer,
    $$LocalProductsTableOrderingComposer,
    $$LocalProductsTableAnnotationComposer,
    $$LocalProductsTableCreateCompanionBuilder,
    $$LocalProductsTableUpdateCompanionBuilder,
    (LocalProduct, $$LocalProductsTableReferences),
    LocalProduct,
    PrefetchHooks Function({bool localProductBarcodesRefs})> {
  $$LocalProductsTableTableManager(_$AppDatabase db, $LocalProductsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String?> categoryId = const Value.absent(),
            Value<String?> unitId = const Value.absent(),
            Value<String?> taxRateId = const Value.absent(),
            Value<String> itemType = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> description = const Value.absent(),
            Value<String?> sku = const Value.absent(),
            Value<String?> hsnSac = const Value.absent(),
            Value<String?> imageUrl = const Value.absent(),
            Value<int> purchasePricePaise = const Value.absent(),
            Value<int> sellingPricePaise = const Value.absent(),
            Value<int?> mrpPaise = const Value.absent(),
            Value<int> discountBps = const Value.absent(),
            Value<int> gstRateBps = const Value.absent(),
            Value<bool> isTaxInclusive = const Value.absent(),
            Value<bool> trackInventory = const Value.absent(),
            Value<double> stockQty = const Value.absent(),
            Value<double> minStockAlert = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalProductsCompanion(
            id: id,
            businessId: businessId,
            categoryId: categoryId,
            unitId: unitId,
            taxRateId: taxRateId,
            itemType: itemType,
            name: name,
            description: description,
            sku: sku,
            hsnSac: hsnSac,
            imageUrl: imageUrl,
            purchasePricePaise: purchasePricePaise,
            sellingPricePaise: sellingPricePaise,
            mrpPaise: mrpPaise,
            discountBps: discountBps,
            gstRateBps: gstRateBps,
            isTaxInclusive: isTaxInclusive,
            trackInventory: trackInventory,
            stockQty: stockQty,
            minStockAlert: minStockAlert,
            isActive: isActive,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            Value<String?> categoryId = const Value.absent(),
            Value<String?> unitId = const Value.absent(),
            Value<String?> taxRateId = const Value.absent(),
            Value<String> itemType = const Value.absent(),
            required String name,
            Value<String?> description = const Value.absent(),
            Value<String?> sku = const Value.absent(),
            Value<String?> hsnSac = const Value.absent(),
            Value<String?> imageUrl = const Value.absent(),
            Value<int> purchasePricePaise = const Value.absent(),
            Value<int> sellingPricePaise = const Value.absent(),
            Value<int?> mrpPaise = const Value.absent(),
            Value<int> discountBps = const Value.absent(),
            Value<int> gstRateBps = const Value.absent(),
            Value<bool> isTaxInclusive = const Value.absent(),
            Value<bool> trackInventory = const Value.absent(),
            Value<double> stockQty = const Value.absent(),
            Value<double> minStockAlert = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalProductsCompanion.insert(
            id: id,
            businessId: businessId,
            categoryId: categoryId,
            unitId: unitId,
            taxRateId: taxRateId,
            itemType: itemType,
            name: name,
            description: description,
            sku: sku,
            hsnSac: hsnSac,
            imageUrl: imageUrl,
            purchasePricePaise: purchasePricePaise,
            sellingPricePaise: sellingPricePaise,
            mrpPaise: mrpPaise,
            discountBps: discountBps,
            gstRateBps: gstRateBps,
            isTaxInclusive: isTaxInclusive,
            trackInventory: trackInventory,
            stockQty: stockQty,
            minStockAlert: minStockAlert,
            isActive: isActive,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalProductsTable, LocalProduct>(table),
                    $$LocalProductsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({localProductBarcodesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (localProductBarcodesRefs) db.localProductBarcodes
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (localProductBarcodesRefs)
                    await $_getPrefetchedDataByColumns<
                            LocalProduct,
                            $LocalProductsTable,
                            LocalProductBarcode,
                            $LocalProductBarcodesTable>(
                        currentTable: table,
                        referencedTable: $$LocalProductsTableReferences
                            ._localProductBarcodesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$LocalProductsTableReferences(db, table, p0)
                                .localProductBarcodesRefs,
                        currentColumn: 'id',
                        referencedColumn: 'product_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$LocalProductsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalProductsTable,
    LocalProduct,
    $$LocalProductsTableFilterComposer,
    $$LocalProductsTableOrderingComposer,
    $$LocalProductsTableAnnotationComposer,
    $$LocalProductsTableCreateCompanionBuilder,
    $$LocalProductsTableUpdateCompanionBuilder,
    (LocalProduct, $$LocalProductsTableReferences),
    LocalProduct,
    PrefetchHooks Function({bool localProductBarcodesRefs})>;
typedef $$LocalProductBarcodesTableCreateCompanionBuilder
    = LocalProductBarcodesCompanion Function({
  required String id,
  required String businessId,
  required String productId,
  required String barcode,
  Value<String> barcodeType,
  Value<bool> isPrimary,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$LocalProductBarcodesTableUpdateCompanionBuilder
    = LocalProductBarcodesCompanion Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> productId,
  Value<String> barcode,
  Value<String> barcodeType,
  Value<bool> isPrimary,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$LocalProductBarcodesTableReferences extends BaseReferences<
    _$AppDatabase, $LocalProductBarcodesTable, LocalProductBarcode> {
  $$LocalProductBarcodesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $LocalProductsTable _productIdTable(_$AppDatabase db) => db
      .localProducts
      .createAlias('local_product_barcodes__product_id__local_products__id');

  $$LocalProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $$LocalProductsTableTableManager($_db, $_db.localProducts)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$LocalProductBarcodesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalProductBarcodesTable> {
  $$LocalProductBarcodesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get barcode => $composableBuilder(
      column: $table.barcode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get barcodeType => $composableBuilder(
      column: $table.barcodeType, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isPrimary => $composableBuilder(
      column: $table.isPrimary, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$LocalProductsTableFilterComposer get productId {
    final $$LocalProductsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productId,
        referencedTable: $db.localProducts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalProductsTableFilterComposer(
              $db: $db,
              $table: $db.localProducts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalProductBarcodesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalProductBarcodesTable> {
  $$LocalProductBarcodesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get barcode => $composableBuilder(
      column: $table.barcode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get barcodeType => $composableBuilder(
      column: $table.barcodeType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isPrimary => $composableBuilder(
      column: $table.isPrimary, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get localRevision => $composableBuilder(
      column: $table.localRevision,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$LocalProductsTableOrderingComposer get productId {
    final $$LocalProductsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productId,
        referencedTable: $db.localProducts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalProductsTableOrderingComposer(
              $db: $db,
              $table: $db.localProducts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalProductBarcodesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalProductBarcodesTable> {
  $$LocalProductBarcodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get barcodeType => $composableBuilder(
      column: $table.barcodeType, builder: (column) => column);

  GeneratedColumn<bool> get isPrimary =>
      $composableBuilder(column: $table.isPrimary, builder: (column) => column);

  GeneratedColumn<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$LocalProductsTableAnnotationComposer get productId {
    final $$LocalProductsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productId,
        referencedTable: $db.localProducts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalProductsTableAnnotationComposer(
              $db: $db,
              $table: $db.localProducts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalProductBarcodesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalProductBarcodesTable,
    LocalProductBarcode,
    $$LocalProductBarcodesTableFilterComposer,
    $$LocalProductBarcodesTableOrderingComposer,
    $$LocalProductBarcodesTableAnnotationComposer,
    $$LocalProductBarcodesTableCreateCompanionBuilder,
    $$LocalProductBarcodesTableUpdateCompanionBuilder,
    (LocalProductBarcode, $$LocalProductBarcodesTableReferences),
    LocalProductBarcode,
    PrefetchHooks Function({bool productId})> {
  $$LocalProductBarcodesTableTableManager(
      _$AppDatabase db, $LocalProductBarcodesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalProductBarcodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalProductBarcodesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalProductBarcodesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> productId = const Value.absent(),
            Value<String> barcode = const Value.absent(),
            Value<String> barcodeType = const Value.absent(),
            Value<bool> isPrimary = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalProductBarcodesCompanion(
            id: id,
            businessId: businessId,
            productId: productId,
            barcode: barcode,
            barcodeType: barcodeType,
            isPrimary: isPrimary,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String productId,
            required String barcode,
            Value<String> barcodeType = const Value.absent(),
            Value<bool> isPrimary = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalProductBarcodesCompanion.insert(
            id: id,
            businessId: businessId,
            productId: productId,
            barcode: barcode,
            barcodeType: barcodeType,
            isPrimary: isPrimary,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalProductBarcodesTable,
                        LocalProductBarcode>(table),
                    $$LocalProductBarcodesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({productId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (productId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.productId,
                    referencedTable: $$LocalProductBarcodesTableReferences
                        ._productIdTable(db),
                    referencedColumn: $$LocalProductBarcodesTableReferences
                        ._productIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$LocalProductBarcodesTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $LocalProductBarcodesTable,
        LocalProductBarcode,
        $$LocalProductBarcodesTableFilterComposer,
        $$LocalProductBarcodesTableOrderingComposer,
        $$LocalProductBarcodesTableAnnotationComposer,
        $$LocalProductBarcodesTableCreateCompanionBuilder,
        $$LocalProductBarcodesTableUpdateCompanionBuilder,
        (LocalProductBarcode, $$LocalProductBarcodesTableReferences),
        LocalProductBarcode,
        PrefetchHooks Function({bool productId})>;
typedef $$LocalInvoicesTableCreateCompanionBuilder = LocalInvoicesCompanion
    Function({
  required String id,
  required String businessId,
  Value<String?> customerId,
  Value<String?> createdBy,
  Value<String?> deviceId,
  Value<String> invoiceType,
  Value<String?> invoiceNumber,
  required String tempLocalNumber,
  Value<String> financialYear,
  Value<String> status,
  Value<DateTime> issueDate,
  Value<DateTime?> dueDate,
  Value<String?> placeOfSupplyState,
  Value<bool> isInterState,
  Value<bool> isReverseCharge,
  Value<bool> isTaxInclusive,
  Value<int> subtotalPaise,
  Value<int> itemDiscountPaise,
  Value<String> discountType,
  Value<int> discountValue,
  Value<int> invoiceDiscountPaise,
  Value<int> taxablePaise,
  Value<int> cgstPaise,
  Value<int> sgstPaise,
  Value<int> igstPaise,
  Value<int> shippingPaise,
  Value<int> otherChargesPaise,
  Value<int> roundOffPaise,
  Value<int> grandTotalPaise,
  Value<int> paidPaise,
  Value<int> balancePaise,
  Value<String?> notes,
  Value<String?> terms,
  Value<DateTime?> validityDate,
  Value<String?> referenceInvoiceId,
  Value<String?> convertedFromId,
  Value<String?> creditDebitReason,
  Value<String?> customerSnapshotJson,
  Value<String?> businessSnapshotJson,
  Value<String?> templateSnapshotJson,
  Value<String?> taxSummaryJson,
  Value<DateTime?> finalizedAt,
  Value<DateTime?> cancelledAt,
  Value<String?> cancelReason,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$LocalInvoicesTableUpdateCompanionBuilder = LocalInvoicesCompanion
    Function({
  Value<String> id,
  Value<String> businessId,
  Value<String?> customerId,
  Value<String?> createdBy,
  Value<String?> deviceId,
  Value<String> invoiceType,
  Value<String?> invoiceNumber,
  Value<String> tempLocalNumber,
  Value<String> financialYear,
  Value<String> status,
  Value<DateTime> issueDate,
  Value<DateTime?> dueDate,
  Value<String?> placeOfSupplyState,
  Value<bool> isInterState,
  Value<bool> isReverseCharge,
  Value<bool> isTaxInclusive,
  Value<int> subtotalPaise,
  Value<int> itemDiscountPaise,
  Value<String> discountType,
  Value<int> discountValue,
  Value<int> invoiceDiscountPaise,
  Value<int> taxablePaise,
  Value<int> cgstPaise,
  Value<int> sgstPaise,
  Value<int> igstPaise,
  Value<int> shippingPaise,
  Value<int> otherChargesPaise,
  Value<int> roundOffPaise,
  Value<int> grandTotalPaise,
  Value<int> paidPaise,
  Value<int> balancePaise,
  Value<String?> notes,
  Value<String?> terms,
  Value<DateTime?> validityDate,
  Value<String?> referenceInvoiceId,
  Value<String?> convertedFromId,
  Value<String?> creditDebitReason,
  Value<String?> customerSnapshotJson,
  Value<String?> businessSnapshotJson,
  Value<String?> templateSnapshotJson,
  Value<String?> taxSummaryJson,
  Value<DateTime?> finalizedAt,
  Value<DateTime?> cancelledAt,
  Value<String?> cancelReason,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$LocalInvoicesTableReferences
    extends BaseReferences<_$AppDatabase, $LocalInvoicesTable, LocalInvoice> {
  $$LocalInvoicesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LocalInvoiceItemsTable, List<LocalInvoiceItem>>
      _localInvoiceItemsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.localInvoiceItems,
              aliasName: 'local_invoices__id__local_invoice_items__invoice_id');

  $$LocalInvoiceItemsTableProcessedTableManager get localInvoiceItemsRefs {
    final manager = $$LocalInvoiceItemsTableTableManager(
            $_db, $_db.localInvoiceItems)
        .filter((f) => f.invoiceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_localInvoiceItemsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$LocalInvoicePaymentsTable,
      List<LocalInvoicePayment>> _localInvoicePaymentsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.localInvoicePayments,
          aliasName: 'local_invoices__id__local_invoice_payments__invoice_id');

  $$LocalInvoicePaymentsTableProcessedTableManager
      get localInvoicePaymentsRefs {
    final manager = $$LocalInvoicePaymentsTableTableManager(
            $_db, $_db.localInvoicePayments)
        .filter((f) => f.invoiceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_localInvoicePaymentsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$LocalInvoicesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalInvoicesTable> {
  $$LocalInvoicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdBy => $composableBuilder(
      column: $table.createdBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deviceId => $composableBuilder(
      column: $table.deviceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get invoiceType => $composableBuilder(
      column: $table.invoiceType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get invoiceNumber => $composableBuilder(
      column: $table.invoiceNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tempLocalNumber => $composableBuilder(
      column: $table.tempLocalNumber,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get financialYear => $composableBuilder(
      column: $table.financialYear, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get issueDate => $composableBuilder(
      column: $table.issueDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get placeOfSupplyState => $composableBuilder(
      column: $table.placeOfSupplyState,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isInterState => $composableBuilder(
      column: $table.isInterState, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isReverseCharge => $composableBuilder(
      column: $table.isReverseCharge,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isTaxInclusive => $composableBuilder(
      column: $table.isTaxInclusive,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get subtotalPaise => $composableBuilder(
      column: $table.subtotalPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get itemDiscountPaise => $composableBuilder(
      column: $table.itemDiscountPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get discountType => $composableBuilder(
      column: $table.discountType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get discountValue => $composableBuilder(
      column: $table.discountValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get invoiceDiscountPaise => $composableBuilder(
      column: $table.invoiceDiscountPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get taxablePaise => $composableBuilder(
      column: $table.taxablePaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cgstPaise => $composableBuilder(
      column: $table.cgstPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sgstPaise => $composableBuilder(
      column: $table.sgstPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get igstPaise => $composableBuilder(
      column: $table.igstPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get shippingPaise => $composableBuilder(
      column: $table.shippingPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get otherChargesPaise => $composableBuilder(
      column: $table.otherChargesPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get roundOffPaise => $composableBuilder(
      column: $table.roundOffPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get grandTotalPaise => $composableBuilder(
      column: $table.grandTotalPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get paidPaise => $composableBuilder(
      column: $table.paidPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get balancePaise => $composableBuilder(
      column: $table.balancePaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get terms => $composableBuilder(
      column: $table.terms, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get validityDate => $composableBuilder(
      column: $table.validityDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get referenceInvoiceId => $composableBuilder(
      column: $table.referenceInvoiceId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get convertedFromId => $composableBuilder(
      column: $table.convertedFromId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get creditDebitReason => $composableBuilder(
      column: $table.creditDebitReason,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerSnapshotJson => $composableBuilder(
      column: $table.customerSnapshotJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessSnapshotJson => $composableBuilder(
      column: $table.businessSnapshotJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get templateSnapshotJson => $composableBuilder(
      column: $table.templateSnapshotJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxSummaryJson => $composableBuilder(
      column: $table.taxSummaryJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get finalizedAt => $composableBuilder(
      column: $table.finalizedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get cancelledAt => $composableBuilder(
      column: $table.cancelledAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cancelReason => $composableBuilder(
      column: $table.cancelReason, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> localInvoiceItemsRefs(
      Expression<bool> Function($$LocalInvoiceItemsTableFilterComposer f) f) {
    final $$LocalInvoiceItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.localInvoiceItems,
        getReferencedColumn: (t) => t.invoiceId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalInvoiceItemsTableFilterComposer(
              $db: $db,
              $table: $db.localInvoiceItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> localInvoicePaymentsRefs(
      Expression<bool> Function($$LocalInvoicePaymentsTableFilterComposer f)
          f) {
    final $$LocalInvoicePaymentsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.localInvoicePayments,
        getReferencedColumn: (t) => t.invoiceId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalInvoicePaymentsTableFilterComposer(
              $db: $db,
              $table: $db.localInvoicePayments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$LocalInvoicesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalInvoicesTable> {
  $$LocalInvoicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdBy => $composableBuilder(
      column: $table.createdBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deviceId => $composableBuilder(
      column: $table.deviceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get invoiceType => $composableBuilder(
      column: $table.invoiceType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get invoiceNumber => $composableBuilder(
      column: $table.invoiceNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tempLocalNumber => $composableBuilder(
      column: $table.tempLocalNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get financialYear => $composableBuilder(
      column: $table.financialYear,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get issueDate => $composableBuilder(
      column: $table.issueDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get placeOfSupplyState => $composableBuilder(
      column: $table.placeOfSupplyState,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isInterState => $composableBuilder(
      column: $table.isInterState,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isReverseCharge => $composableBuilder(
      column: $table.isReverseCharge,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isTaxInclusive => $composableBuilder(
      column: $table.isTaxInclusive,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get subtotalPaise => $composableBuilder(
      column: $table.subtotalPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get itemDiscountPaise => $composableBuilder(
      column: $table.itemDiscountPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get discountType => $composableBuilder(
      column: $table.discountType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get discountValue => $composableBuilder(
      column: $table.discountValue,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get invoiceDiscountPaise => $composableBuilder(
      column: $table.invoiceDiscountPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get taxablePaise => $composableBuilder(
      column: $table.taxablePaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cgstPaise => $composableBuilder(
      column: $table.cgstPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sgstPaise => $composableBuilder(
      column: $table.sgstPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get igstPaise => $composableBuilder(
      column: $table.igstPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get shippingPaise => $composableBuilder(
      column: $table.shippingPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get otherChargesPaise => $composableBuilder(
      column: $table.otherChargesPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get roundOffPaise => $composableBuilder(
      column: $table.roundOffPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get grandTotalPaise => $composableBuilder(
      column: $table.grandTotalPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get paidPaise => $composableBuilder(
      column: $table.paidPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get balancePaise => $composableBuilder(
      column: $table.balancePaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get terms => $composableBuilder(
      column: $table.terms, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get validityDate => $composableBuilder(
      column: $table.validityDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get referenceInvoiceId => $composableBuilder(
      column: $table.referenceInvoiceId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get convertedFromId => $composableBuilder(
      column: $table.convertedFromId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get creditDebitReason => $composableBuilder(
      column: $table.creditDebitReason,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerSnapshotJson => $composableBuilder(
      column: $table.customerSnapshotJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessSnapshotJson => $composableBuilder(
      column: $table.businessSnapshotJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get templateSnapshotJson => $composableBuilder(
      column: $table.templateSnapshotJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxSummaryJson => $composableBuilder(
      column: $table.taxSummaryJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get finalizedAt => $composableBuilder(
      column: $table.finalizedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get cancelledAt => $composableBuilder(
      column: $table.cancelledAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cancelReason => $composableBuilder(
      column: $table.cancelReason,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get localRevision => $composableBuilder(
      column: $table.localRevision,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalInvoicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalInvoicesTable> {
  $$LocalInvoicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get invoiceType => $composableBuilder(
      column: $table.invoiceType, builder: (column) => column);

  GeneratedColumn<String> get invoiceNumber => $composableBuilder(
      column: $table.invoiceNumber, builder: (column) => column);

  GeneratedColumn<String> get tempLocalNumber => $composableBuilder(
      column: $table.tempLocalNumber, builder: (column) => column);

  GeneratedColumn<String> get financialYear => $composableBuilder(
      column: $table.financialYear, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get issueDate =>
      $composableBuilder(column: $table.issueDate, builder: (column) => column);

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get placeOfSupplyState => $composableBuilder(
      column: $table.placeOfSupplyState, builder: (column) => column);

  GeneratedColumn<bool> get isInterState => $composableBuilder(
      column: $table.isInterState, builder: (column) => column);

  GeneratedColumn<bool> get isReverseCharge => $composableBuilder(
      column: $table.isReverseCharge, builder: (column) => column);

  GeneratedColumn<bool> get isTaxInclusive => $composableBuilder(
      column: $table.isTaxInclusive, builder: (column) => column);

  GeneratedColumn<int> get subtotalPaise => $composableBuilder(
      column: $table.subtotalPaise, builder: (column) => column);

  GeneratedColumn<int> get itemDiscountPaise => $composableBuilder(
      column: $table.itemDiscountPaise, builder: (column) => column);

  GeneratedColumn<String> get discountType => $composableBuilder(
      column: $table.discountType, builder: (column) => column);

  GeneratedColumn<int> get discountValue => $composableBuilder(
      column: $table.discountValue, builder: (column) => column);

  GeneratedColumn<int> get invoiceDiscountPaise => $composableBuilder(
      column: $table.invoiceDiscountPaise, builder: (column) => column);

  GeneratedColumn<int> get taxablePaise => $composableBuilder(
      column: $table.taxablePaise, builder: (column) => column);

  GeneratedColumn<int> get cgstPaise =>
      $composableBuilder(column: $table.cgstPaise, builder: (column) => column);

  GeneratedColumn<int> get sgstPaise =>
      $composableBuilder(column: $table.sgstPaise, builder: (column) => column);

  GeneratedColumn<int> get igstPaise =>
      $composableBuilder(column: $table.igstPaise, builder: (column) => column);

  GeneratedColumn<int> get shippingPaise => $composableBuilder(
      column: $table.shippingPaise, builder: (column) => column);

  GeneratedColumn<int> get otherChargesPaise => $composableBuilder(
      column: $table.otherChargesPaise, builder: (column) => column);

  GeneratedColumn<int> get roundOffPaise => $composableBuilder(
      column: $table.roundOffPaise, builder: (column) => column);

  GeneratedColumn<int> get grandTotalPaise => $composableBuilder(
      column: $table.grandTotalPaise, builder: (column) => column);

  GeneratedColumn<int> get paidPaise =>
      $composableBuilder(column: $table.paidPaise, builder: (column) => column);

  GeneratedColumn<int> get balancePaise => $composableBuilder(
      column: $table.balancePaise, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get terms =>
      $composableBuilder(column: $table.terms, builder: (column) => column);

  GeneratedColumn<DateTime> get validityDate => $composableBuilder(
      column: $table.validityDate, builder: (column) => column);

  GeneratedColumn<String> get referenceInvoiceId => $composableBuilder(
      column: $table.referenceInvoiceId, builder: (column) => column);

  GeneratedColumn<String> get convertedFromId => $composableBuilder(
      column: $table.convertedFromId, builder: (column) => column);

  GeneratedColumn<String> get creditDebitReason => $composableBuilder(
      column: $table.creditDebitReason, builder: (column) => column);

  GeneratedColumn<String> get customerSnapshotJson => $composableBuilder(
      column: $table.customerSnapshotJson, builder: (column) => column);

  GeneratedColumn<String> get businessSnapshotJson => $composableBuilder(
      column: $table.businessSnapshotJson, builder: (column) => column);

  GeneratedColumn<String> get templateSnapshotJson => $composableBuilder(
      column: $table.templateSnapshotJson, builder: (column) => column);

  GeneratedColumn<String> get taxSummaryJson => $composableBuilder(
      column: $table.taxSummaryJson, builder: (column) => column);

  GeneratedColumn<DateTime> get finalizedAt => $composableBuilder(
      column: $table.finalizedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get cancelledAt => $composableBuilder(
      column: $table.cancelledAt, builder: (column) => column);

  GeneratedColumn<String> get cancelReason => $composableBuilder(
      column: $table.cancelReason, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> localInvoiceItemsRefs<T extends Object>(
      Expression<T> Function($$LocalInvoiceItemsTableAnnotationComposer a) f) {
    final $$LocalInvoiceItemsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.localInvoiceItems,
            getReferencedColumn: (t) => t.invoiceId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$LocalInvoiceItemsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.localInvoiceItems,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> localInvoicePaymentsRefs<T extends Object>(
      Expression<T> Function($$LocalInvoicePaymentsTableAnnotationComposer a)
          f) {
    final $$LocalInvoicePaymentsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.localInvoicePayments,
            getReferencedColumn: (t) => t.invoiceId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$LocalInvoicePaymentsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.localInvoicePayments,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$LocalInvoicesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalInvoicesTable,
    LocalInvoice,
    $$LocalInvoicesTableFilterComposer,
    $$LocalInvoicesTableOrderingComposer,
    $$LocalInvoicesTableAnnotationComposer,
    $$LocalInvoicesTableCreateCompanionBuilder,
    $$LocalInvoicesTableUpdateCompanionBuilder,
    (LocalInvoice, $$LocalInvoicesTableReferences),
    LocalInvoice,
    PrefetchHooks Function(
        {bool localInvoiceItemsRefs, bool localInvoicePaymentsRefs})> {
  $$LocalInvoicesTableTableManager(_$AppDatabase db, $LocalInvoicesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalInvoicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalInvoicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalInvoicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String?> customerId = const Value.absent(),
            Value<String?> createdBy = const Value.absent(),
            Value<String?> deviceId = const Value.absent(),
            Value<String> invoiceType = const Value.absent(),
            Value<String?> invoiceNumber = const Value.absent(),
            Value<String> tempLocalNumber = const Value.absent(),
            Value<String> financialYear = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime> issueDate = const Value.absent(),
            Value<DateTime?> dueDate = const Value.absent(),
            Value<String?> placeOfSupplyState = const Value.absent(),
            Value<bool> isInterState = const Value.absent(),
            Value<bool> isReverseCharge = const Value.absent(),
            Value<bool> isTaxInclusive = const Value.absent(),
            Value<int> subtotalPaise = const Value.absent(),
            Value<int> itemDiscountPaise = const Value.absent(),
            Value<String> discountType = const Value.absent(),
            Value<int> discountValue = const Value.absent(),
            Value<int> invoiceDiscountPaise = const Value.absent(),
            Value<int> taxablePaise = const Value.absent(),
            Value<int> cgstPaise = const Value.absent(),
            Value<int> sgstPaise = const Value.absent(),
            Value<int> igstPaise = const Value.absent(),
            Value<int> shippingPaise = const Value.absent(),
            Value<int> otherChargesPaise = const Value.absent(),
            Value<int> roundOffPaise = const Value.absent(),
            Value<int> grandTotalPaise = const Value.absent(),
            Value<int> paidPaise = const Value.absent(),
            Value<int> balancePaise = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> terms = const Value.absent(),
            Value<DateTime?> validityDate = const Value.absent(),
            Value<String?> referenceInvoiceId = const Value.absent(),
            Value<String?> convertedFromId = const Value.absent(),
            Value<String?> creditDebitReason = const Value.absent(),
            Value<String?> customerSnapshotJson = const Value.absent(),
            Value<String?> businessSnapshotJson = const Value.absent(),
            Value<String?> templateSnapshotJson = const Value.absent(),
            Value<String?> taxSummaryJson = const Value.absent(),
            Value<DateTime?> finalizedAt = const Value.absent(),
            Value<DateTime?> cancelledAt = const Value.absent(),
            Value<String?> cancelReason = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalInvoicesCompanion(
            id: id,
            businessId: businessId,
            customerId: customerId,
            createdBy: createdBy,
            deviceId: deviceId,
            invoiceType: invoiceType,
            invoiceNumber: invoiceNumber,
            tempLocalNumber: tempLocalNumber,
            financialYear: financialYear,
            status: status,
            issueDate: issueDate,
            dueDate: dueDate,
            placeOfSupplyState: placeOfSupplyState,
            isInterState: isInterState,
            isReverseCharge: isReverseCharge,
            isTaxInclusive: isTaxInclusive,
            subtotalPaise: subtotalPaise,
            itemDiscountPaise: itemDiscountPaise,
            discountType: discountType,
            discountValue: discountValue,
            invoiceDiscountPaise: invoiceDiscountPaise,
            taxablePaise: taxablePaise,
            cgstPaise: cgstPaise,
            sgstPaise: sgstPaise,
            igstPaise: igstPaise,
            shippingPaise: shippingPaise,
            otherChargesPaise: otherChargesPaise,
            roundOffPaise: roundOffPaise,
            grandTotalPaise: grandTotalPaise,
            paidPaise: paidPaise,
            balancePaise: balancePaise,
            notes: notes,
            terms: terms,
            validityDate: validityDate,
            referenceInvoiceId: referenceInvoiceId,
            convertedFromId: convertedFromId,
            creditDebitReason: creditDebitReason,
            customerSnapshotJson: customerSnapshotJson,
            businessSnapshotJson: businessSnapshotJson,
            templateSnapshotJson: templateSnapshotJson,
            taxSummaryJson: taxSummaryJson,
            finalizedAt: finalizedAt,
            cancelledAt: cancelledAt,
            cancelReason: cancelReason,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            Value<String?> customerId = const Value.absent(),
            Value<String?> createdBy = const Value.absent(),
            Value<String?> deviceId = const Value.absent(),
            Value<String> invoiceType = const Value.absent(),
            Value<String?> invoiceNumber = const Value.absent(),
            required String tempLocalNumber,
            Value<String> financialYear = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime> issueDate = const Value.absent(),
            Value<DateTime?> dueDate = const Value.absent(),
            Value<String?> placeOfSupplyState = const Value.absent(),
            Value<bool> isInterState = const Value.absent(),
            Value<bool> isReverseCharge = const Value.absent(),
            Value<bool> isTaxInclusive = const Value.absent(),
            Value<int> subtotalPaise = const Value.absent(),
            Value<int> itemDiscountPaise = const Value.absent(),
            Value<String> discountType = const Value.absent(),
            Value<int> discountValue = const Value.absent(),
            Value<int> invoiceDiscountPaise = const Value.absent(),
            Value<int> taxablePaise = const Value.absent(),
            Value<int> cgstPaise = const Value.absent(),
            Value<int> sgstPaise = const Value.absent(),
            Value<int> igstPaise = const Value.absent(),
            Value<int> shippingPaise = const Value.absent(),
            Value<int> otherChargesPaise = const Value.absent(),
            Value<int> roundOffPaise = const Value.absent(),
            Value<int> grandTotalPaise = const Value.absent(),
            Value<int> paidPaise = const Value.absent(),
            Value<int> balancePaise = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> terms = const Value.absent(),
            Value<DateTime?> validityDate = const Value.absent(),
            Value<String?> referenceInvoiceId = const Value.absent(),
            Value<String?> convertedFromId = const Value.absent(),
            Value<String?> creditDebitReason = const Value.absent(),
            Value<String?> customerSnapshotJson = const Value.absent(),
            Value<String?> businessSnapshotJson = const Value.absent(),
            Value<String?> templateSnapshotJson = const Value.absent(),
            Value<String?> taxSummaryJson = const Value.absent(),
            Value<DateTime?> finalizedAt = const Value.absent(),
            Value<DateTime?> cancelledAt = const Value.absent(),
            Value<String?> cancelReason = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalInvoicesCompanion.insert(
            id: id,
            businessId: businessId,
            customerId: customerId,
            createdBy: createdBy,
            deviceId: deviceId,
            invoiceType: invoiceType,
            invoiceNumber: invoiceNumber,
            tempLocalNumber: tempLocalNumber,
            financialYear: financialYear,
            status: status,
            issueDate: issueDate,
            dueDate: dueDate,
            placeOfSupplyState: placeOfSupplyState,
            isInterState: isInterState,
            isReverseCharge: isReverseCharge,
            isTaxInclusive: isTaxInclusive,
            subtotalPaise: subtotalPaise,
            itemDiscountPaise: itemDiscountPaise,
            discountType: discountType,
            discountValue: discountValue,
            invoiceDiscountPaise: invoiceDiscountPaise,
            taxablePaise: taxablePaise,
            cgstPaise: cgstPaise,
            sgstPaise: sgstPaise,
            igstPaise: igstPaise,
            shippingPaise: shippingPaise,
            otherChargesPaise: otherChargesPaise,
            roundOffPaise: roundOffPaise,
            grandTotalPaise: grandTotalPaise,
            paidPaise: paidPaise,
            balancePaise: balancePaise,
            notes: notes,
            terms: terms,
            validityDate: validityDate,
            referenceInvoiceId: referenceInvoiceId,
            convertedFromId: convertedFromId,
            creditDebitReason: creditDebitReason,
            customerSnapshotJson: customerSnapshotJson,
            businessSnapshotJson: businessSnapshotJson,
            templateSnapshotJson: templateSnapshotJson,
            taxSummaryJson: taxSummaryJson,
            finalizedAt: finalizedAt,
            cancelledAt: cancelledAt,
            cancelReason: cancelReason,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalInvoicesTable, LocalInvoice>(table),
                    $$LocalInvoicesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {localInvoiceItemsRefs = false,
              localInvoicePaymentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (localInvoiceItemsRefs) db.localInvoiceItems,
                if (localInvoicePaymentsRefs) db.localInvoicePayments
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (localInvoiceItemsRefs)
                    await $_getPrefetchedDataByColumns<
                            LocalInvoice,
                            $LocalInvoicesTable,
                            LocalInvoiceItem,
                            $LocalInvoiceItemsTable>(
                        currentTable: table,
                        referencedTable: $$LocalInvoicesTableReferences
                            ._localInvoiceItemsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$LocalInvoicesTableReferences(db, table, p0)
                                .localInvoiceItemsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'invoice_id',
                        typedResults: items),
                  if (localInvoicePaymentsRefs)
                    await $_getPrefetchedDataByColumns<
                            LocalInvoice,
                            $LocalInvoicesTable,
                            LocalInvoicePayment,
                            $LocalInvoicePaymentsTable>(
                        currentTable: table,
                        referencedTable: $$LocalInvoicesTableReferences
                            ._localInvoicePaymentsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$LocalInvoicesTableReferences(db, table, p0)
                                .localInvoicePaymentsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'invoice_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$LocalInvoicesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalInvoicesTable,
    LocalInvoice,
    $$LocalInvoicesTableFilterComposer,
    $$LocalInvoicesTableOrderingComposer,
    $$LocalInvoicesTableAnnotationComposer,
    $$LocalInvoicesTableCreateCompanionBuilder,
    $$LocalInvoicesTableUpdateCompanionBuilder,
    (LocalInvoice, $$LocalInvoicesTableReferences),
    LocalInvoice,
    PrefetchHooks Function(
        {bool localInvoiceItemsRefs, bool localInvoicePaymentsRefs})>;
typedef $$LocalInvoiceItemsTableCreateCompanionBuilder
    = LocalInvoiceItemsCompanion Function({
  required String id,
  required String businessId,
  required String invoiceId,
  Value<String?> productId,
  Value<int> lineOrder,
  required String itemName,
  Value<String?> description,
  Value<String?> sku,
  Value<String?> hsnSac,
  Value<String?> unitCode,
  Value<double> quantity,
  Value<int> unitPricePaise,
  Value<String> discountType,
  Value<int> discountValue,
  Value<int> discountPaise,
  Value<bool> isTaxInclusive,
  Value<bool> isExempt,
  Value<int> gstRateBps,
  Value<int> taxablePaise,
  Value<int> cgstPaise,
  Value<int> sgstPaise,
  Value<int> igstPaise,
  Value<int> lineTotalPaise,
  Value<bool> isCustomItem,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$LocalInvoiceItemsTableUpdateCompanionBuilder
    = LocalInvoiceItemsCompanion Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> invoiceId,
  Value<String?> productId,
  Value<int> lineOrder,
  Value<String> itemName,
  Value<String?> description,
  Value<String?> sku,
  Value<String?> hsnSac,
  Value<String?> unitCode,
  Value<double> quantity,
  Value<int> unitPricePaise,
  Value<String> discountType,
  Value<int> discountValue,
  Value<int> discountPaise,
  Value<bool> isTaxInclusive,
  Value<bool> isExempt,
  Value<int> gstRateBps,
  Value<int> taxablePaise,
  Value<int> cgstPaise,
  Value<int> sgstPaise,
  Value<int> igstPaise,
  Value<int> lineTotalPaise,
  Value<bool> isCustomItem,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$LocalInvoiceItemsTableReferences extends BaseReferences<
    _$AppDatabase, $LocalInvoiceItemsTable, LocalInvoiceItem> {
  $$LocalInvoiceItemsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $LocalInvoicesTable _invoiceIdTable(_$AppDatabase db) =>
      db.localInvoices
          .createAlias('local_invoice_items__invoice_id__local_invoices__id');

  $$LocalInvoicesTableProcessedTableManager get invoiceId {
    final $_column = $_itemColumn<String>('invoice_id')!;

    final manager = $$LocalInvoicesTableTableManager($_db, $_db.localInvoices)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_invoiceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$LocalInvoiceItemsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalInvoiceItemsTable> {
  $$LocalInvoiceItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get productId => $composableBuilder(
      column: $table.productId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lineOrder => $composableBuilder(
      column: $table.lineOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get itemName => $composableBuilder(
      column: $table.itemName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sku => $composableBuilder(
      column: $table.sku, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hsnSac => $composableBuilder(
      column: $table.hsnSac, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unitCode => $composableBuilder(
      column: $table.unitCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get unitPricePaise => $composableBuilder(
      column: $table.unitPricePaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get discountType => $composableBuilder(
      column: $table.discountType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get discountValue => $composableBuilder(
      column: $table.discountValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get discountPaise => $composableBuilder(
      column: $table.discountPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isTaxInclusive => $composableBuilder(
      column: $table.isTaxInclusive,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isExempt => $composableBuilder(
      column: $table.isExempt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get gstRateBps => $composableBuilder(
      column: $table.gstRateBps, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get taxablePaise => $composableBuilder(
      column: $table.taxablePaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cgstPaise => $composableBuilder(
      column: $table.cgstPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sgstPaise => $composableBuilder(
      column: $table.sgstPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get igstPaise => $composableBuilder(
      column: $table.igstPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lineTotalPaise => $composableBuilder(
      column: $table.lineTotalPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isCustomItem => $composableBuilder(
      column: $table.isCustomItem, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  $$LocalInvoicesTableFilterComposer get invoiceId {
    final $$LocalInvoicesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.invoiceId,
        referencedTable: $db.localInvoices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalInvoicesTableFilterComposer(
              $db: $db,
              $table: $db.localInvoices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalInvoiceItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalInvoiceItemsTable> {
  $$LocalInvoiceItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get productId => $composableBuilder(
      column: $table.productId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lineOrder => $composableBuilder(
      column: $table.lineOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemName => $composableBuilder(
      column: $table.itemName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sku => $composableBuilder(
      column: $table.sku, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hsnSac => $composableBuilder(
      column: $table.hsnSac, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unitCode => $composableBuilder(
      column: $table.unitCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get unitPricePaise => $composableBuilder(
      column: $table.unitPricePaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get discountType => $composableBuilder(
      column: $table.discountType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get discountValue => $composableBuilder(
      column: $table.discountValue,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get discountPaise => $composableBuilder(
      column: $table.discountPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isTaxInclusive => $composableBuilder(
      column: $table.isTaxInclusive,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isExempt => $composableBuilder(
      column: $table.isExempt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get gstRateBps => $composableBuilder(
      column: $table.gstRateBps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get taxablePaise => $composableBuilder(
      column: $table.taxablePaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cgstPaise => $composableBuilder(
      column: $table.cgstPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sgstPaise => $composableBuilder(
      column: $table.sgstPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get igstPaise => $composableBuilder(
      column: $table.igstPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lineTotalPaise => $composableBuilder(
      column: $table.lineTotalPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isCustomItem => $composableBuilder(
      column: $table.isCustomItem,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get localRevision => $composableBuilder(
      column: $table.localRevision,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  $$LocalInvoicesTableOrderingComposer get invoiceId {
    final $$LocalInvoicesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.invoiceId,
        referencedTable: $db.localInvoices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalInvoicesTableOrderingComposer(
              $db: $db,
              $table: $db.localInvoices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalInvoiceItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalInvoiceItemsTable> {
  $$LocalInvoiceItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<int> get lineOrder =>
      $composableBuilder(column: $table.lineOrder, builder: (column) => column);

  GeneratedColumn<String> get itemName =>
      $composableBuilder(column: $table.itemName, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get sku =>
      $composableBuilder(column: $table.sku, builder: (column) => column);

  GeneratedColumn<String> get hsnSac =>
      $composableBuilder(column: $table.hsnSac, builder: (column) => column);

  GeneratedColumn<String> get unitCode =>
      $composableBuilder(column: $table.unitCode, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get unitPricePaise => $composableBuilder(
      column: $table.unitPricePaise, builder: (column) => column);

  GeneratedColumn<String> get discountType => $composableBuilder(
      column: $table.discountType, builder: (column) => column);

  GeneratedColumn<int> get discountValue => $composableBuilder(
      column: $table.discountValue, builder: (column) => column);

  GeneratedColumn<int> get discountPaise => $composableBuilder(
      column: $table.discountPaise, builder: (column) => column);

  GeneratedColumn<bool> get isTaxInclusive => $composableBuilder(
      column: $table.isTaxInclusive, builder: (column) => column);

  GeneratedColumn<bool> get isExempt =>
      $composableBuilder(column: $table.isExempt, builder: (column) => column);

  GeneratedColumn<int> get gstRateBps => $composableBuilder(
      column: $table.gstRateBps, builder: (column) => column);

  GeneratedColumn<int> get taxablePaise => $composableBuilder(
      column: $table.taxablePaise, builder: (column) => column);

  GeneratedColumn<int> get cgstPaise =>
      $composableBuilder(column: $table.cgstPaise, builder: (column) => column);

  GeneratedColumn<int> get sgstPaise =>
      $composableBuilder(column: $table.sgstPaise, builder: (column) => column);

  GeneratedColumn<int> get igstPaise =>
      $composableBuilder(column: $table.igstPaise, builder: (column) => column);

  GeneratedColumn<int> get lineTotalPaise => $composableBuilder(
      column: $table.lineTotalPaise, builder: (column) => column);

  GeneratedColumn<bool> get isCustomItem => $composableBuilder(
      column: $table.isCustomItem, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$LocalInvoicesTableAnnotationComposer get invoiceId {
    final $$LocalInvoicesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.invoiceId,
        referencedTable: $db.localInvoices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalInvoicesTableAnnotationComposer(
              $db: $db,
              $table: $db.localInvoices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalInvoiceItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalInvoiceItemsTable,
    LocalInvoiceItem,
    $$LocalInvoiceItemsTableFilterComposer,
    $$LocalInvoiceItemsTableOrderingComposer,
    $$LocalInvoiceItemsTableAnnotationComposer,
    $$LocalInvoiceItemsTableCreateCompanionBuilder,
    $$LocalInvoiceItemsTableUpdateCompanionBuilder,
    (LocalInvoiceItem, $$LocalInvoiceItemsTableReferences),
    LocalInvoiceItem,
    PrefetchHooks Function({bool invoiceId})> {
  $$LocalInvoiceItemsTableTableManager(
      _$AppDatabase db, $LocalInvoiceItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalInvoiceItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalInvoiceItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalInvoiceItemsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> invoiceId = const Value.absent(),
            Value<String?> productId = const Value.absent(),
            Value<int> lineOrder = const Value.absent(),
            Value<String> itemName = const Value.absent(),
            Value<String?> description = const Value.absent(),
            Value<String?> sku = const Value.absent(),
            Value<String?> hsnSac = const Value.absent(),
            Value<String?> unitCode = const Value.absent(),
            Value<double> quantity = const Value.absent(),
            Value<int> unitPricePaise = const Value.absent(),
            Value<String> discountType = const Value.absent(),
            Value<int> discountValue = const Value.absent(),
            Value<int> discountPaise = const Value.absent(),
            Value<bool> isTaxInclusive = const Value.absent(),
            Value<bool> isExempt = const Value.absent(),
            Value<int> gstRateBps = const Value.absent(),
            Value<int> taxablePaise = const Value.absent(),
            Value<int> cgstPaise = const Value.absent(),
            Value<int> sgstPaise = const Value.absent(),
            Value<int> igstPaise = const Value.absent(),
            Value<int> lineTotalPaise = const Value.absent(),
            Value<bool> isCustomItem = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalInvoiceItemsCompanion(
            id: id,
            businessId: businessId,
            invoiceId: invoiceId,
            productId: productId,
            lineOrder: lineOrder,
            itemName: itemName,
            description: description,
            sku: sku,
            hsnSac: hsnSac,
            unitCode: unitCode,
            quantity: quantity,
            unitPricePaise: unitPricePaise,
            discountType: discountType,
            discountValue: discountValue,
            discountPaise: discountPaise,
            isTaxInclusive: isTaxInclusive,
            isExempt: isExempt,
            gstRateBps: gstRateBps,
            taxablePaise: taxablePaise,
            cgstPaise: cgstPaise,
            sgstPaise: sgstPaise,
            igstPaise: igstPaise,
            lineTotalPaise: lineTotalPaise,
            isCustomItem: isCustomItem,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String invoiceId,
            Value<String?> productId = const Value.absent(),
            Value<int> lineOrder = const Value.absent(),
            required String itemName,
            Value<String?> description = const Value.absent(),
            Value<String?> sku = const Value.absent(),
            Value<String?> hsnSac = const Value.absent(),
            Value<String?> unitCode = const Value.absent(),
            Value<double> quantity = const Value.absent(),
            Value<int> unitPricePaise = const Value.absent(),
            Value<String> discountType = const Value.absent(),
            Value<int> discountValue = const Value.absent(),
            Value<int> discountPaise = const Value.absent(),
            Value<bool> isTaxInclusive = const Value.absent(),
            Value<bool> isExempt = const Value.absent(),
            Value<int> gstRateBps = const Value.absent(),
            Value<int> taxablePaise = const Value.absent(),
            Value<int> cgstPaise = const Value.absent(),
            Value<int> sgstPaise = const Value.absent(),
            Value<int> igstPaise = const Value.absent(),
            Value<int> lineTotalPaise = const Value.absent(),
            Value<bool> isCustomItem = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalInvoiceItemsCompanion.insert(
            id: id,
            businessId: businessId,
            invoiceId: invoiceId,
            productId: productId,
            lineOrder: lineOrder,
            itemName: itemName,
            description: description,
            sku: sku,
            hsnSac: hsnSac,
            unitCode: unitCode,
            quantity: quantity,
            unitPricePaise: unitPricePaise,
            discountType: discountType,
            discountValue: discountValue,
            discountPaise: discountPaise,
            isTaxInclusive: isTaxInclusive,
            isExempt: isExempt,
            gstRateBps: gstRateBps,
            taxablePaise: taxablePaise,
            cgstPaise: cgstPaise,
            sgstPaise: sgstPaise,
            igstPaise: igstPaise,
            lineTotalPaise: lineTotalPaise,
            isCustomItem: isCustomItem,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalInvoiceItemsTable, LocalInvoiceItem>(
                        table),
                    $$LocalInvoiceItemsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({invoiceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (invoiceId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.invoiceId,
                    referencedTable:
                        $$LocalInvoiceItemsTableReferences._invoiceIdTable(db),
                    referencedColumn: $$LocalInvoiceItemsTableReferences
                        ._invoiceIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$LocalInvoiceItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalInvoiceItemsTable,
    LocalInvoiceItem,
    $$LocalInvoiceItemsTableFilterComposer,
    $$LocalInvoiceItemsTableOrderingComposer,
    $$LocalInvoiceItemsTableAnnotationComposer,
    $$LocalInvoiceItemsTableCreateCompanionBuilder,
    $$LocalInvoiceItemsTableUpdateCompanionBuilder,
    (LocalInvoiceItem, $$LocalInvoiceItemsTableReferences),
    LocalInvoiceItem,
    PrefetchHooks Function({bool invoiceId})>;
typedef $$LocalInvoicePaymentsTableCreateCompanionBuilder
    = LocalInvoicePaymentsCompanion Function({
  required String id,
  required String businessId,
  required String invoiceId,
  Value<String?> customerId,
  Value<String?> recordedBy,
  Value<String> mode,
  required int amountPaise,
  Value<bool> isRefund,
  Value<String> status,
  Value<String> paymentSource,
  Value<String?> referenceNo,
  required String idempotencyKey,
  Value<String?> notes,
  Value<DateTime> paidAt,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$LocalInvoicePaymentsTableUpdateCompanionBuilder
    = LocalInvoicePaymentsCompanion Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> invoiceId,
  Value<String?> customerId,
  Value<String?> recordedBy,
  Value<String> mode,
  Value<int> amountPaise,
  Value<bool> isRefund,
  Value<String> status,
  Value<String> paymentSource,
  Value<String?> referenceNo,
  Value<String> idempotencyKey,
  Value<String?> notes,
  Value<DateTime> paidAt,
  Value<int> version,
  Value<int> localRevision,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$LocalInvoicePaymentsTableReferences extends BaseReferences<
    _$AppDatabase, $LocalInvoicePaymentsTable, LocalInvoicePayment> {
  $$LocalInvoicePaymentsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $LocalInvoicesTable _invoiceIdTable(_$AppDatabase db) => db
      .localInvoices
      .createAlias('local_invoice_payments__invoice_id__local_invoices__id');

  $$LocalInvoicesTableProcessedTableManager get invoiceId {
    final $_column = $_itemColumn<String>('invoice_id')!;

    final manager = $$LocalInvoicesTableTableManager($_db, $_db.localInvoices)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_invoiceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$LocalInvoicePaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalInvoicePaymentsTable> {
  $$LocalInvoicePaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recordedBy => $composableBuilder(
      column: $table.recordedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mode => $composableBuilder(
      column: $table.mode, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountPaise => $composableBuilder(
      column: $table.amountPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isRefund => $composableBuilder(
      column: $table.isRefund, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get paymentSource => $composableBuilder(
      column: $table.paymentSource, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get referenceNo => $composableBuilder(
      column: $table.referenceNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
      column: $table.idempotencyKey,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get paidAt => $composableBuilder(
      column: $table.paidAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  $$LocalInvoicesTableFilterComposer get invoiceId {
    final $$LocalInvoicesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.invoiceId,
        referencedTable: $db.localInvoices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalInvoicesTableFilterComposer(
              $db: $db,
              $table: $db.localInvoices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalInvoicePaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalInvoicePaymentsTable> {
  $$LocalInvoicePaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recordedBy => $composableBuilder(
      column: $table.recordedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mode => $composableBuilder(
      column: $table.mode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountPaise => $composableBuilder(
      column: $table.amountPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isRefund => $composableBuilder(
      column: $table.isRefund, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paymentSource => $composableBuilder(
      column: $table.paymentSource,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get referenceNo => $composableBuilder(
      column: $table.referenceNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
      column: $table.idempotencyKey,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get paidAt => $composableBuilder(
      column: $table.paidAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get localRevision => $composableBuilder(
      column: $table.localRevision,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  $$LocalInvoicesTableOrderingComposer get invoiceId {
    final $$LocalInvoicesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.invoiceId,
        referencedTable: $db.localInvoices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalInvoicesTableOrderingComposer(
              $db: $db,
              $table: $db.localInvoices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalInvoicePaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalInvoicePaymentsTable> {
  $$LocalInvoicePaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => column);

  GeneratedColumn<String> get recordedBy => $composableBuilder(
      column: $table.recordedBy, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
      column: $table.amountPaise, builder: (column) => column);

  GeneratedColumn<bool> get isRefund =>
      $composableBuilder(column: $table.isRefund, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get paymentSource => $composableBuilder(
      column: $table.paymentSource, builder: (column) => column);

  GeneratedColumn<String> get referenceNo => $composableBuilder(
      column: $table.referenceNo, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
      column: $table.idempotencyKey, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get localRevision => $composableBuilder(
      column: $table.localRevision, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$LocalInvoicesTableAnnotationComposer get invoiceId {
    final $$LocalInvoicesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.invoiceId,
        referencedTable: $db.localInvoices,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LocalInvoicesTableAnnotationComposer(
              $db: $db,
              $table: $db.localInvoices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LocalInvoicePaymentsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalInvoicePaymentsTable,
    LocalInvoicePayment,
    $$LocalInvoicePaymentsTableFilterComposer,
    $$LocalInvoicePaymentsTableOrderingComposer,
    $$LocalInvoicePaymentsTableAnnotationComposer,
    $$LocalInvoicePaymentsTableCreateCompanionBuilder,
    $$LocalInvoicePaymentsTableUpdateCompanionBuilder,
    (LocalInvoicePayment, $$LocalInvoicePaymentsTableReferences),
    LocalInvoicePayment,
    PrefetchHooks Function({bool invoiceId})> {
  $$LocalInvoicePaymentsTableTableManager(
      _$AppDatabase db, $LocalInvoicePaymentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalInvoicePaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalInvoicePaymentsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalInvoicePaymentsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> invoiceId = const Value.absent(),
            Value<String?> customerId = const Value.absent(),
            Value<String?> recordedBy = const Value.absent(),
            Value<String> mode = const Value.absent(),
            Value<int> amountPaise = const Value.absent(),
            Value<bool> isRefund = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> paymentSource = const Value.absent(),
            Value<String?> referenceNo = const Value.absent(),
            Value<String> idempotencyKey = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> paidAt = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalInvoicePaymentsCompanion(
            id: id,
            businessId: businessId,
            invoiceId: invoiceId,
            customerId: customerId,
            recordedBy: recordedBy,
            mode: mode,
            amountPaise: amountPaise,
            isRefund: isRefund,
            status: status,
            paymentSource: paymentSource,
            referenceNo: referenceNo,
            idempotencyKey: idempotencyKey,
            notes: notes,
            paidAt: paidAt,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String invoiceId,
            Value<String?> customerId = const Value.absent(),
            Value<String?> recordedBy = const Value.absent(),
            Value<String> mode = const Value.absent(),
            required int amountPaise,
            Value<bool> isRefund = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> paymentSource = const Value.absent(),
            Value<String?> referenceNo = const Value.absent(),
            required String idempotencyKey,
            Value<String?> notes = const Value.absent(),
            Value<DateTime> paidAt = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> localRevision = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalInvoicePaymentsCompanion.insert(
            id: id,
            businessId: businessId,
            invoiceId: invoiceId,
            customerId: customerId,
            recordedBy: recordedBy,
            mode: mode,
            amountPaise: amountPaise,
            isRefund: isRefund,
            status: status,
            paymentSource: paymentSource,
            referenceNo: referenceNo,
            idempotencyKey: idempotencyKey,
            notes: notes,
            paidAt: paidAt,
            version: version,
            localRevision: localRevision,
            syncStatus: syncStatus,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalInvoicePaymentsTable,
                        LocalInvoicePayment>(table),
                    $$LocalInvoicePaymentsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({invoiceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (invoiceId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.invoiceId,
                    referencedTable: $$LocalInvoicePaymentsTableReferences
                        ._invoiceIdTable(db),
                    referencedColumn: $$LocalInvoicePaymentsTableReferences
                        ._invoiceIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$LocalInvoicePaymentsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $LocalInvoicePaymentsTable,
        LocalInvoicePayment,
        $$LocalInvoicePaymentsTableFilterComposer,
        $$LocalInvoicePaymentsTableOrderingComposer,
        $$LocalInvoicePaymentsTableAnnotationComposer,
        $$LocalInvoicePaymentsTableCreateCompanionBuilder,
        $$LocalInvoicePaymentsTableUpdateCompanionBuilder,
        (LocalInvoicePayment, $$LocalInvoicePaymentsTableReferences),
        LocalInvoicePayment,
        PrefetchHooks Function({bool invoiceId})>;
typedef $$SyncOutboxTableCreateCompanionBuilder = SyncOutboxCompanion Function({
  required String operationId,
  required String businessId,
  required String entityType,
  required String entityId,
  required String action,
  Value<int?> baseVersion,
  required String payloadJson,
  Value<String> status,
  Value<int> retryCount,
  Value<DateTime?> nextRetryAt,
  Value<String?> lastError,
  Value<String?> conflictServerJson,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$SyncOutboxTableUpdateCompanionBuilder = SyncOutboxCompanion Function({
  Value<String> operationId,
  Value<String> businessId,
  Value<String> entityType,
  Value<String> entityId,
  Value<String> action,
  Value<int?> baseVersion,
  Value<String> payloadJson,
  Value<String> status,
  Value<int> retryCount,
  Value<DateTime?> nextRetryAt,
  Value<String?> lastError,
  Value<String?> conflictServerJson,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$SyncOutboxTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get operationId => $composableBuilder(
      column: $table.operationId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get baseVersion => $composableBuilder(
      column: $table.baseVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextRetryAt => $composableBuilder(
      column: $table.nextRetryAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get conflictServerJson => $composableBuilder(
      column: $table.conflictServerJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$SyncOutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get operationId => $composableBuilder(
      column: $table.operationId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get baseVersion => $composableBuilder(
      column: $table.baseVersion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextRetryAt => $composableBuilder(
      column: $table.nextRetryAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get conflictServerJson => $composableBuilder(
      column: $table.conflictServerJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncOutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get operationId => $composableBuilder(
      column: $table.operationId, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<int> get baseVersion => $composableBuilder(
      column: $table.baseVersion, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => column);

  GeneratedColumn<DateTime> get nextRetryAt => $composableBuilder(
      column: $table.nextRetryAt, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get conflictServerJson => $composableBuilder(
      column: $table.conflictServerJson, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SyncOutboxTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncOutboxTable,
    SyncOutboxData,
    $$SyncOutboxTableFilterComposer,
    $$SyncOutboxTableOrderingComposer,
    $$SyncOutboxTableAnnotationComposer,
    $$SyncOutboxTableCreateCompanionBuilder,
    $$SyncOutboxTableUpdateCompanionBuilder,
    (
      SyncOutboxData,
      BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>
    ),
    SyncOutboxData,
    PrefetchHooks Function()> {
  $$SyncOutboxTableTableManager(_$AppDatabase db, $SyncOutboxTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> operationId = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String> entityId = const Value.absent(),
            Value<String> action = const Value.absent(),
            Value<int?> baseVersion = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<DateTime?> nextRetryAt = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<String?> conflictServerJson = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncOutboxCompanion(
            operationId: operationId,
            businessId: businessId,
            entityType: entityType,
            entityId: entityId,
            action: action,
            baseVersion: baseVersion,
            payloadJson: payloadJson,
            status: status,
            retryCount: retryCount,
            nextRetryAt: nextRetryAt,
            lastError: lastError,
            conflictServerJson: conflictServerJson,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String operationId,
            required String businessId,
            required String entityType,
            required String entityId,
            required String action,
            Value<int?> baseVersion = const Value.absent(),
            required String payloadJson,
            Value<String> status = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<DateTime?> nextRetryAt = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<String?> conflictServerJson = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncOutboxCompanion.insert(
            operationId: operationId,
            businessId: businessId,
            entityType: entityType,
            entityId: entityId,
            action: action,
            baseVersion: baseVersion,
            payloadJson: payloadJson,
            status: status,
            retryCount: retryCount,
            nextRetryAt: nextRetryAt,
            lastError: lastError,
            conflictServerJson: conflictServerJson,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SyncOutboxTable, SyncOutboxData>(table),
                    BaseReferences<_$AppDatabase, $SyncOutboxTable,
                        SyncOutboxData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncOutboxTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncOutboxTable,
    SyncOutboxData,
    $$SyncOutboxTableFilterComposer,
    $$SyncOutboxTableOrderingComposer,
    $$SyncOutboxTableAnnotationComposer,
    $$SyncOutboxTableCreateCompanionBuilder,
    $$SyncOutboxTableUpdateCompanionBuilder,
    (
      SyncOutboxData,
      BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>
    ),
    SyncOutboxData,
    PrefetchHooks Function()>;
typedef $$SyncMetaTableCreateCompanionBuilder = SyncMetaCompanion Function({
  required String businessId,
  Value<DateTime?> lastPullAt,
  Value<DateTime?> lastPushAt,
  Value<int> rowid,
});
typedef $$SyncMetaTableUpdateCompanionBuilder = SyncMetaCompanion Function({
  Value<String> businessId,
  Value<DateTime?> lastPullAt,
  Value<DateTime?> lastPushAt,
  Value<int> rowid,
});

class $$SyncMetaTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetaTable> {
  $$SyncMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastPullAt => $composableBuilder(
      column: $table.lastPullAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastPushAt => $composableBuilder(
      column: $table.lastPushAt, builder: (column) => ColumnFilters(column));
}

class $$SyncMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetaTable> {
  $$SyncMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastPullAt => $composableBuilder(
      column: $table.lastPullAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastPushAt => $composableBuilder(
      column: $table.lastPushAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetaTable> {
  $$SyncMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<DateTime> get lastPullAt => $composableBuilder(
      column: $table.lastPullAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastPushAt => $composableBuilder(
      column: $table.lastPushAt, builder: (column) => column);
}

class $$SyncMetaTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncMetaTable,
    SyncMetaData,
    $$SyncMetaTableFilterComposer,
    $$SyncMetaTableOrderingComposer,
    $$SyncMetaTableAnnotationComposer,
    $$SyncMetaTableCreateCompanionBuilder,
    $$SyncMetaTableUpdateCompanionBuilder,
    (SyncMetaData, BaseReferences<_$AppDatabase, $SyncMetaTable, SyncMetaData>),
    SyncMetaData,
    PrefetchHooks Function()> {
  $$SyncMetaTableTableManager(_$AppDatabase db, $SyncMetaTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> businessId = const Value.absent(),
            Value<DateTime?> lastPullAt = const Value.absent(),
            Value<DateTime?> lastPushAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMetaCompanion(
            businessId: businessId,
            lastPullAt: lastPullAt,
            lastPushAt: lastPushAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String businessId,
            Value<DateTime?> lastPullAt = const Value.absent(),
            Value<DateTime?> lastPushAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMetaCompanion.insert(
            businessId: businessId,
            lastPullAt: lastPullAt,
            lastPushAt: lastPushAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SyncMetaTable, SyncMetaData>(table),
                    BaseReferences<_$AppDatabase, $SyncMetaTable, SyncMetaData>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncMetaTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncMetaTable,
    SyncMetaData,
    $$SyncMetaTableFilterComposer,
    $$SyncMetaTableOrderingComposer,
    $$SyncMetaTableAnnotationComposer,
    $$SyncMetaTableCreateCompanionBuilder,
    $$SyncMetaTableUpdateCompanionBuilder,
    (SyncMetaData, BaseReferences<_$AppDatabase, $SyncMetaTable, SyncMetaData>),
    SyncMetaData,
    PrefetchHooks Function()>;
typedef $$SyncLogsTableCreateCompanionBuilder = SyncLogsCompanion Function({
  required String id,
  required String operationId,
  required String businessId,
  required String entityType,
  required String entityId,
  required String action,
  required String status,
  Value<String?> errorMessage,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$SyncLogsTableUpdateCompanionBuilder = SyncLogsCompanion Function({
  Value<String> id,
  Value<String> operationId,
  Value<String> businessId,
  Value<String> entityType,
  Value<String> entityId,
  Value<String> action,
  Value<String> status,
  Value<String?> errorMessage,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$SyncLogsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncLogsTable> {
  $$SyncLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get operationId => $composableBuilder(
      column: $table.operationId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get errorMessage => $composableBuilder(
      column: $table.errorMessage, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$SyncLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncLogsTable> {
  $$SyncLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get operationId => $composableBuilder(
      column: $table.operationId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get errorMessage => $composableBuilder(
      column: $table.errorMessage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncLogsTable> {
  $$SyncLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get operationId => $composableBuilder(
      column: $table.operationId, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
      column: $table.errorMessage, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SyncLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncLogsTable,
    SyncLog,
    $$SyncLogsTableFilterComposer,
    $$SyncLogsTableOrderingComposer,
    $$SyncLogsTableAnnotationComposer,
    $$SyncLogsTableCreateCompanionBuilder,
    $$SyncLogsTableUpdateCompanionBuilder,
    (SyncLog, BaseReferences<_$AppDatabase, $SyncLogsTable, SyncLog>),
    SyncLog,
    PrefetchHooks Function()> {
  $$SyncLogsTableTableManager(_$AppDatabase db, $SyncLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> operationId = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String> entityId = const Value.absent(),
            Value<String> action = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> errorMessage = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncLogsCompanion(
            id: id,
            operationId: operationId,
            businessId: businessId,
            entityType: entityType,
            entityId: entityId,
            action: action,
            status: status,
            errorMessage: errorMessage,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String operationId,
            required String businessId,
            required String entityType,
            required String entityId,
            required String action,
            required String status,
            Value<String?> errorMessage = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncLogsCompanion.insert(
            id: id,
            operationId: operationId,
            businessId: businessId,
            entityType: entityType,
            entityId: entityId,
            action: action,
            status: status,
            errorMessage: errorMessage,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SyncLogsTable, SyncLog>(table),
                    BaseReferences<_$AppDatabase, $SyncLogsTable, SyncLog>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncLogsTable,
    SyncLog,
    $$SyncLogsTableFilterComposer,
    $$SyncLogsTableOrderingComposer,
    $$SyncLogsTableAnnotationComposer,
    $$SyncLogsTableCreateCompanionBuilder,
    $$SyncLogsTableUpdateCompanionBuilder,
    (SyncLog, BaseReferences<_$AppDatabase, $SyncLogsTable, SyncLog>),
    SyncLog,
    PrefetchHooks Function()>;
typedef $$SyncConflictsTableCreateCompanionBuilder = SyncConflictsCompanion
    Function({
  required String id,
  required String operationId,
  required String businessId,
  required String entityType,
  required String entityId,
  required String clientPayloadJson,
  required String serverSnapshotJson,
  Value<String> status,
  Value<String?> resolution,
  Value<DateTime> createdAt,
  Value<DateTime?> resolvedAt,
  Value<int> rowid,
});
typedef $$SyncConflictsTableUpdateCompanionBuilder = SyncConflictsCompanion
    Function({
  Value<String> id,
  Value<String> operationId,
  Value<String> businessId,
  Value<String> entityType,
  Value<String> entityId,
  Value<String> clientPayloadJson,
  Value<String> serverSnapshotJson,
  Value<String> status,
  Value<String?> resolution,
  Value<DateTime> createdAt,
  Value<DateTime?> resolvedAt,
  Value<int> rowid,
});

class $$SyncConflictsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncConflictsTable> {
  $$SyncConflictsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get operationId => $composableBuilder(
      column: $table.operationId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clientPayloadJson => $composableBuilder(
      column: $table.clientPayloadJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serverSnapshotJson => $composableBuilder(
      column: $table.serverSnapshotJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get resolution => $composableBuilder(
      column: $table.resolution, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get resolvedAt => $composableBuilder(
      column: $table.resolvedAt, builder: (column) => ColumnFilters(column));
}

class $$SyncConflictsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncConflictsTable> {
  $$SyncConflictsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get operationId => $composableBuilder(
      column: $table.operationId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clientPayloadJson => $composableBuilder(
      column: $table.clientPayloadJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serverSnapshotJson => $composableBuilder(
      column: $table.serverSnapshotJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get resolution => $composableBuilder(
      column: $table.resolution, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get resolvedAt => $composableBuilder(
      column: $table.resolvedAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncConflictsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncConflictsTable> {
  $$SyncConflictsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get operationId => $composableBuilder(
      column: $table.operationId, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get clientPayloadJson => $composableBuilder(
      column: $table.clientPayloadJson, builder: (column) => column);

  GeneratedColumn<String> get serverSnapshotJson => $composableBuilder(
      column: $table.serverSnapshotJson, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get resolution => $composableBuilder(
      column: $table.resolution, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get resolvedAt => $composableBuilder(
      column: $table.resolvedAt, builder: (column) => column);
}

class $$SyncConflictsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncConflictsTable,
    SyncConflict,
    $$SyncConflictsTableFilterComposer,
    $$SyncConflictsTableOrderingComposer,
    $$SyncConflictsTableAnnotationComposer,
    $$SyncConflictsTableCreateCompanionBuilder,
    $$SyncConflictsTableUpdateCompanionBuilder,
    (
      SyncConflict,
      BaseReferences<_$AppDatabase, $SyncConflictsTable, SyncConflict>
    ),
    SyncConflict,
    PrefetchHooks Function()> {
  $$SyncConflictsTableTableManager(_$AppDatabase db, $SyncConflictsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncConflictsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncConflictsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncConflictsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> operationId = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String> entityId = const Value.absent(),
            Value<String> clientPayloadJson = const Value.absent(),
            Value<String> serverSnapshotJson = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> resolution = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> resolvedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncConflictsCompanion(
            id: id,
            operationId: operationId,
            businessId: businessId,
            entityType: entityType,
            entityId: entityId,
            clientPayloadJson: clientPayloadJson,
            serverSnapshotJson: serverSnapshotJson,
            status: status,
            resolution: resolution,
            createdAt: createdAt,
            resolvedAt: resolvedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String operationId,
            required String businessId,
            required String entityType,
            required String entityId,
            required String clientPayloadJson,
            required String serverSnapshotJson,
            Value<String> status = const Value.absent(),
            Value<String?> resolution = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> resolvedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncConflictsCompanion.insert(
            id: id,
            operationId: operationId,
            businessId: businessId,
            entityType: entityType,
            entityId: entityId,
            clientPayloadJson: clientPayloadJson,
            serverSnapshotJson: serverSnapshotJson,
            status: status,
            resolution: resolution,
            createdAt: createdAt,
            resolvedAt: resolvedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SyncConflictsTable, SyncConflict>(table),
                    BaseReferences<_$AppDatabase, $SyncConflictsTable,
                        SyncConflict>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncConflictsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncConflictsTable,
    SyncConflict,
    $$SyncConflictsTableFilterComposer,
    $$SyncConflictsTableOrderingComposer,
    $$SyncConflictsTableAnnotationComposer,
    $$SyncConflictsTableCreateCompanionBuilder,
    $$SyncConflictsTableUpdateCompanionBuilder,
    (
      SyncConflict,
      BaseReferences<_$AppDatabase, $SyncConflictsTable, SyncConflict>
    ),
    SyncConflict,
    PrefetchHooks Function()>;
typedef $$DeviceInformationTableCreateCompanionBuilder
    = DeviceInformationCompanion Function({
  required String deviceUuid,
  Value<String> platform,
  Value<String> appVersion,
  Value<DateTime?> lastHeartbeatAt,
  Value<String?> lastSyncCursor,
  Value<DateTime> registeredAt,
  Value<int> rowid,
});
typedef $$DeviceInformationTableUpdateCompanionBuilder
    = DeviceInformationCompanion Function({
  Value<String> deviceUuid,
  Value<String> platform,
  Value<String> appVersion,
  Value<DateTime?> lastHeartbeatAt,
  Value<String?> lastSyncCursor,
  Value<DateTime> registeredAt,
  Value<int> rowid,
});

class $$DeviceInformationTableFilterComposer
    extends Composer<_$AppDatabase, $DeviceInformationTable> {
  $$DeviceInformationTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get deviceUuid => $composableBuilder(
      column: $table.deviceUuid, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get platform => $composableBuilder(
      column: $table.platform, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get appVersion => $composableBuilder(
      column: $table.appVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastHeartbeatAt => $composableBuilder(
      column: $table.lastHeartbeatAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastSyncCursor => $composableBuilder(
      column: $table.lastSyncCursor,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get registeredAt => $composableBuilder(
      column: $table.registeredAt, builder: (column) => ColumnFilters(column));
}

class $$DeviceInformationTableOrderingComposer
    extends Composer<_$AppDatabase, $DeviceInformationTable> {
  $$DeviceInformationTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get deviceUuid => $composableBuilder(
      column: $table.deviceUuid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get platform => $composableBuilder(
      column: $table.platform, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get appVersion => $composableBuilder(
      column: $table.appVersion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastHeartbeatAt => $composableBuilder(
      column: $table.lastHeartbeatAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastSyncCursor => $composableBuilder(
      column: $table.lastSyncCursor,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get registeredAt => $composableBuilder(
      column: $table.registeredAt,
      builder: (column) => ColumnOrderings(column));
}

class $$DeviceInformationTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeviceInformationTable> {
  $$DeviceInformationTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get deviceUuid => $composableBuilder(
      column: $table.deviceUuid, builder: (column) => column);

  GeneratedColumn<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<String> get appVersion => $composableBuilder(
      column: $table.appVersion, builder: (column) => column);

  GeneratedColumn<DateTime> get lastHeartbeatAt => $composableBuilder(
      column: $table.lastHeartbeatAt, builder: (column) => column);

  GeneratedColumn<String> get lastSyncCursor => $composableBuilder(
      column: $table.lastSyncCursor, builder: (column) => column);

  GeneratedColumn<DateTime> get registeredAt => $composableBuilder(
      column: $table.registeredAt, builder: (column) => column);
}

class $$DeviceInformationTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DeviceInformationTable,
    DeviceInformationData,
    $$DeviceInformationTableFilterComposer,
    $$DeviceInformationTableOrderingComposer,
    $$DeviceInformationTableAnnotationComposer,
    $$DeviceInformationTableCreateCompanionBuilder,
    $$DeviceInformationTableUpdateCompanionBuilder,
    (
      DeviceInformationData,
      BaseReferences<_$AppDatabase, $DeviceInformationTable,
          DeviceInformationData>
    ),
    DeviceInformationData,
    PrefetchHooks Function()> {
  $$DeviceInformationTableTableManager(
      _$AppDatabase db, $DeviceInformationTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeviceInformationTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeviceInformationTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeviceInformationTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> deviceUuid = const Value.absent(),
            Value<String> platform = const Value.absent(),
            Value<String> appVersion = const Value.absent(),
            Value<DateTime?> lastHeartbeatAt = const Value.absent(),
            Value<String?> lastSyncCursor = const Value.absent(),
            Value<DateTime> registeredAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DeviceInformationCompanion(
            deviceUuid: deviceUuid,
            platform: platform,
            appVersion: appVersion,
            lastHeartbeatAt: lastHeartbeatAt,
            lastSyncCursor: lastSyncCursor,
            registeredAt: registeredAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String deviceUuid,
            Value<String> platform = const Value.absent(),
            Value<String> appVersion = const Value.absent(),
            Value<DateTime?> lastHeartbeatAt = const Value.absent(),
            Value<String?> lastSyncCursor = const Value.absent(),
            Value<DateTime> registeredAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DeviceInformationCompanion.insert(
            deviceUuid: deviceUuid,
            platform: platform,
            appVersion: appVersion,
            lastHeartbeatAt: lastHeartbeatAt,
            lastSyncCursor: lastSyncCursor,
            registeredAt: registeredAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$DeviceInformationTable, DeviceInformationData>(
                        table),
                    BaseReferences<_$AppDatabase, $DeviceInformationTable,
                        DeviceInformationData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DeviceInformationTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DeviceInformationTable,
    DeviceInformationData,
    $$DeviceInformationTableFilterComposer,
    $$DeviceInformationTableOrderingComposer,
    $$DeviceInformationTableAnnotationComposer,
    $$DeviceInformationTableCreateCompanionBuilder,
    $$DeviceInformationTableUpdateCompanionBuilder,
    (
      DeviceInformationData,
      BaseReferences<_$AppDatabase, $DeviceInformationTable,
          DeviceInformationData>
    ),
    DeviceInformationData,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalUsersTableTableManager get localUsers =>
      $$LocalUsersTableTableManager(_db, _db.localUsers);
  $$LocalBusinessesTableTableManager get localBusinesses =>
      $$LocalBusinessesTableTableManager(_db, _db.localBusinesses);
  $$LocalBusinessMembersTableTableManager get localBusinessMembers =>
      $$LocalBusinessMembersTableTableManager(_db, _db.localBusinessMembers);
  $$LocalBusinessSettingsTableTableManager get localBusinessSettings =>
      $$LocalBusinessSettingsTableTableManager(_db, _db.localBusinessSettings);
  $$LocalCustomersTableTableManager get localCustomers =>
      $$LocalCustomersTableTableManager(_db, _db.localCustomers);
  $$LocalCustomerAddressesTableTableManager get localCustomerAddresses =>
      $$LocalCustomerAddressesTableTableManager(
          _db, _db.localCustomerAddresses);
  $$LocalCategoriesTableTableManager get localCategories =>
      $$LocalCategoriesTableTableManager(_db, _db.localCategories);
  $$LocalUnitsTableTableManager get localUnits =>
      $$LocalUnitsTableTableManager(_db, _db.localUnits);
  $$LocalTaxRatesTableTableManager get localTaxRates =>
      $$LocalTaxRatesTableTableManager(_db, _db.localTaxRates);
  $$LocalProductsTableTableManager get localProducts =>
      $$LocalProductsTableTableManager(_db, _db.localProducts);
  $$LocalProductBarcodesTableTableManager get localProductBarcodes =>
      $$LocalProductBarcodesTableTableManager(_db, _db.localProductBarcodes);
  $$LocalInvoicesTableTableManager get localInvoices =>
      $$LocalInvoicesTableTableManager(_db, _db.localInvoices);
  $$LocalInvoiceItemsTableTableManager get localInvoiceItems =>
      $$LocalInvoiceItemsTableTableManager(_db, _db.localInvoiceItems);
  $$LocalInvoicePaymentsTableTableManager get localInvoicePayments =>
      $$LocalInvoicePaymentsTableTableManager(_db, _db.localInvoicePayments);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
  $$SyncMetaTableTableManager get syncMeta =>
      $$SyncMetaTableTableManager(_db, _db.syncMeta);
  $$SyncLogsTableTableManager get syncLogs =>
      $$SyncLogsTableTableManager(_db, _db.syncLogs);
  $$SyncConflictsTableTableManager get syncConflicts =>
      $$SyncConflictsTableTableManager(_db, _db.syncConflicts);
  $$DeviceInformationTableTableManager get deviceInformation =>
      $$DeviceInformationTableTableManager(_db, _db.deviceInformation);
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CachedBloodRequestsTable extends CachedBloodRequests
    with TableInfo<$CachedBloodRequestsTable, CachedBloodRequest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedBloodRequestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requesterIdMeta = const VerificationMeta(
    'requesterId',
  );
  @override
  late final GeneratedColumn<String> requesterId = GeneratedColumn<String>(
    'requester_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hospitalMeta = const VerificationMeta(
    'hospital',
  );
  @override
  late final GeneratedColumn<String> hospital = GeneratedColumn<String>(
    'hospital',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _areaMeta = const VerificationMeta('area');
  @override
  late final GeneratedColumn<String> area = GeneratedColumn<String>(
    'area',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _bloodTypeNeededMeta = const VerificationMeta(
    'bloodTypeNeeded',
  );
  @override
  late final GeneratedColumn<String> bloodTypeNeeded = GeneratedColumn<String>(
    'blood_type_needed',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitsNeededMeta = const VerificationMeta(
    'unitsNeeded',
  );
  @override
  late final GeneratedColumn<int> unitsNeeded = GeneratedColumn<int>(
    'units_needed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urgencyMeta = const VerificationMeta(
    'urgency',
  );
  @override
  late final GeneratedColumn<String> urgency = GeneratedColumn<String>(
    'urgency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    requesterId,
    hospital,
    area,
    bloodTypeNeeded,
    unitsNeeded,
    latitude,
    longitude,
    urgency,
    status,
    createdAt,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_blood_requests';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedBloodRequest> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('requester_id')) {
      context.handle(
        _requesterIdMeta,
        requesterId.isAcceptableOrUnknown(
          data['requester_id']!,
          _requesterIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requesterIdMeta);
    }
    if (data.containsKey('hospital')) {
      context.handle(
        _hospitalMeta,
        hospital.isAcceptableOrUnknown(data['hospital']!, _hospitalMeta),
      );
    } else if (isInserting) {
      context.missing(_hospitalMeta);
    }
    if (data.containsKey('area')) {
      context.handle(
        _areaMeta,
        area.isAcceptableOrUnknown(data['area']!, _areaMeta),
      );
    }
    if (data.containsKey('blood_type_needed')) {
      context.handle(
        _bloodTypeNeededMeta,
        bloodTypeNeeded.isAcceptableOrUnknown(
          data['blood_type_needed']!,
          _bloodTypeNeededMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bloodTypeNeededMeta);
    }
    if (data.containsKey('units_needed')) {
      context.handle(
        _unitsNeededMeta,
        unitsNeeded.isAcceptableOrUnknown(
          data['units_needed']!,
          _unitsNeededMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unitsNeededMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('urgency')) {
      context.handle(
        _urgencyMeta,
        urgency.isAcceptableOrUnknown(data['urgency']!, _urgencyMeta),
      );
    } else if (isInserting) {
      context.missing(_urgencyMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedBloodRequest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedBloodRequest(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      requesterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}requester_id'],
      )!,
      hospital: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hospital'],
      )!,
      area: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area'],
      )!,
      bloodTypeNeeded: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blood_type_needed'],
      )!,
      unitsNeeded: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}units_needed'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      urgency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}urgency'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $CachedBloodRequestsTable createAlias(String alias) {
    return $CachedBloodRequestsTable(attachedDatabase, alias);
  }
}

class CachedBloodRequest extends DataClass
    implements Insertable<CachedBloodRequest> {
  final String id;
  final String requesterId;
  final String hospital;
  final String area;
  final String bloodTypeNeeded;
  final int unitsNeeded;
  final double latitude;
  final double longitude;
  final String urgency;
  final String status;
  final DateTime createdAt;
  final DateTime cachedAt;
  const CachedBloodRequest({
    required this.id,
    required this.requesterId,
    required this.hospital,
    required this.area,
    required this.bloodTypeNeeded,
    required this.unitsNeeded,
    required this.latitude,
    required this.longitude,
    required this.urgency,
    required this.status,
    required this.createdAt,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['requester_id'] = Variable<String>(requesterId);
    map['hospital'] = Variable<String>(hospital);
    map['area'] = Variable<String>(area);
    map['blood_type_needed'] = Variable<String>(bloodTypeNeeded);
    map['units_needed'] = Variable<int>(unitsNeeded);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['urgency'] = Variable<String>(urgency);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedBloodRequestsCompanion toCompanion(bool nullToAbsent) {
    return CachedBloodRequestsCompanion(
      id: Value(id),
      requesterId: Value(requesterId),
      hospital: Value(hospital),
      area: Value(area),
      bloodTypeNeeded: Value(bloodTypeNeeded),
      unitsNeeded: Value(unitsNeeded),
      latitude: Value(latitude),
      longitude: Value(longitude),
      urgency: Value(urgency),
      status: Value(status),
      createdAt: Value(createdAt),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedBloodRequest.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedBloodRequest(
      id: serializer.fromJson<String>(json['id']),
      requesterId: serializer.fromJson<String>(json['requesterId']),
      hospital: serializer.fromJson<String>(json['hospital']),
      area: serializer.fromJson<String>(json['area']),
      bloodTypeNeeded: serializer.fromJson<String>(json['bloodTypeNeeded']),
      unitsNeeded: serializer.fromJson<int>(json['unitsNeeded']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      urgency: serializer.fromJson<String>(json['urgency']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'requesterId': serializer.toJson<String>(requesterId),
      'hospital': serializer.toJson<String>(hospital),
      'area': serializer.toJson<String>(area),
      'bloodTypeNeeded': serializer.toJson<String>(bloodTypeNeeded),
      'unitsNeeded': serializer.toJson<int>(unitsNeeded),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'urgency': serializer.toJson<String>(urgency),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedBloodRequest copyWith({
    String? id,
    String? requesterId,
    String? hospital,
    String? area,
    String? bloodTypeNeeded,
    int? unitsNeeded,
    double? latitude,
    double? longitude,
    String? urgency,
    String? status,
    DateTime? createdAt,
    DateTime? cachedAt,
  }) => CachedBloodRequest(
    id: id ?? this.id,
    requesterId: requesterId ?? this.requesterId,
    hospital: hospital ?? this.hospital,
    area: area ?? this.area,
    bloodTypeNeeded: bloodTypeNeeded ?? this.bloodTypeNeeded,
    unitsNeeded: unitsNeeded ?? this.unitsNeeded,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    urgency: urgency ?? this.urgency,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  CachedBloodRequest copyWithCompanion(CachedBloodRequestsCompanion data) {
    return CachedBloodRequest(
      id: data.id.present ? data.id.value : this.id,
      requesterId: data.requesterId.present
          ? data.requesterId.value
          : this.requesterId,
      hospital: data.hospital.present ? data.hospital.value : this.hospital,
      area: data.area.present ? data.area.value : this.area,
      bloodTypeNeeded: data.bloodTypeNeeded.present
          ? data.bloodTypeNeeded.value
          : this.bloodTypeNeeded,
      unitsNeeded: data.unitsNeeded.present
          ? data.unitsNeeded.value
          : this.unitsNeeded,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      urgency: data.urgency.present ? data.urgency.value : this.urgency,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedBloodRequest(')
          ..write('id: $id, ')
          ..write('requesterId: $requesterId, ')
          ..write('hospital: $hospital, ')
          ..write('area: $area, ')
          ..write('bloodTypeNeeded: $bloodTypeNeeded, ')
          ..write('unitsNeeded: $unitsNeeded, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('urgency: $urgency, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    requesterId,
    hospital,
    area,
    bloodTypeNeeded,
    unitsNeeded,
    latitude,
    longitude,
    urgency,
    status,
    createdAt,
    cachedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedBloodRequest &&
          other.id == this.id &&
          other.requesterId == this.requesterId &&
          other.hospital == this.hospital &&
          other.area == this.area &&
          other.bloodTypeNeeded == this.bloodTypeNeeded &&
          other.unitsNeeded == this.unitsNeeded &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.urgency == this.urgency &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.cachedAt == this.cachedAt);
}

class CachedBloodRequestsCompanion extends UpdateCompanion<CachedBloodRequest> {
  final Value<String> id;
  final Value<String> requesterId;
  final Value<String> hospital;
  final Value<String> area;
  final Value<String> bloodTypeNeeded;
  final Value<int> unitsNeeded;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<String> urgency;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedBloodRequestsCompanion({
    this.id = const Value.absent(),
    this.requesterId = const Value.absent(),
    this.hospital = const Value.absent(),
    this.area = const Value.absent(),
    this.bloodTypeNeeded = const Value.absent(),
    this.unitsNeeded = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.urgency = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedBloodRequestsCompanion.insert({
    required String id,
    required String requesterId,
    required String hospital,
    this.area = const Value.absent(),
    required String bloodTypeNeeded,
    required int unitsNeeded,
    required double latitude,
    required double longitude,
    required String urgency,
    required String status,
    required DateTime createdAt,
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       requesterId = Value(requesterId),
       hospital = Value(hospital),
       bloodTypeNeeded = Value(bloodTypeNeeded),
       unitsNeeded = Value(unitsNeeded),
       latitude = Value(latitude),
       longitude = Value(longitude),
       urgency = Value(urgency),
       status = Value(status),
       createdAt = Value(createdAt),
       cachedAt = Value(cachedAt);
  static Insertable<CachedBloodRequest> custom({
    Expression<String>? id,
    Expression<String>? requesterId,
    Expression<String>? hospital,
    Expression<String>? area,
    Expression<String>? bloodTypeNeeded,
    Expression<int>? unitsNeeded,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? urgency,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (requesterId != null) 'requester_id': requesterId,
      if (hospital != null) 'hospital': hospital,
      if (area != null) 'area': area,
      if (bloodTypeNeeded != null) 'blood_type_needed': bloodTypeNeeded,
      if (unitsNeeded != null) 'units_needed': unitsNeeded,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (urgency != null) 'urgency': urgency,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedBloodRequestsCompanion copyWith({
    Value<String>? id,
    Value<String>? requesterId,
    Value<String>? hospital,
    Value<String>? area,
    Value<String>? bloodTypeNeeded,
    Value<int>? unitsNeeded,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<String>? urgency,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return CachedBloodRequestsCompanion(
      id: id ?? this.id,
      requesterId: requesterId ?? this.requesterId,
      hospital: hospital ?? this.hospital,
      area: area ?? this.area,
      bloodTypeNeeded: bloodTypeNeeded ?? this.bloodTypeNeeded,
      unitsNeeded: unitsNeeded ?? this.unitsNeeded,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      urgency: urgency ?? this.urgency,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (requesterId.present) {
      map['requester_id'] = Variable<String>(requesterId.value);
    }
    if (hospital.present) {
      map['hospital'] = Variable<String>(hospital.value);
    }
    if (area.present) {
      map['area'] = Variable<String>(area.value);
    }
    if (bloodTypeNeeded.present) {
      map['blood_type_needed'] = Variable<String>(bloodTypeNeeded.value);
    }
    if (unitsNeeded.present) {
      map['units_needed'] = Variable<int>(unitsNeeded.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (urgency.present) {
      map['urgency'] = Variable<String>(urgency.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedBloodRequestsCompanion(')
          ..write('id: $id, ')
          ..write('requesterId: $requesterId, ')
          ..write('hospital: $hospital, ')
          ..write('area: $area, ')
          ..write('bloodTypeNeeded: $bloodTypeNeeded, ')
          ..write('unitsNeeded: $unitsNeeded, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('urgency: $urgency, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedDonorProfilesTable extends CachedDonorProfiles
    with TableInfo<$CachedDonorProfilesTable, CachedDonorProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedDonorProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _areaMeta = const VerificationMeta('area');
  @override
  late final GeneratedColumn<String> area = GeneratedColumn<String>(
    'area',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bloodTypeMeta = const VerificationMeta(
    'bloodType',
  );
  @override
  late final GeneratedColumn<String> bloodType = GeneratedColumn<String>(
    'blood_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastDonationMeta = const VerificationMeta(
    'lastDonation',
  );
  @override
  late final GeneratedColumn<DateTime> lastDonation = GeneratedColumn<DateTime>(
    'last_donation',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isAvailableMeta = const VerificationMeta(
    'isAvailable',
  );
  @override
  late final GeneratedColumn<bool> isAvailable = GeneratedColumn<bool>(
    'is_available',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_available" IN (0, 1))',
    ),
  );
  static const VerificationMeta _isVisibleMeta = const VerificationMeta(
    'isVisible',
  );
  @override
  late final GeneratedColumn<bool> isVisible = GeneratedColumn<bool>(
    'is_visible',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_visible" IN (0, 1))',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    area,
    bloodType,
    lastDonation,
    latitude,
    longitude,
    isAvailable,
    isVisible,
    updatedAt,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_donor_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedDonorProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('area')) {
      context.handle(
        _areaMeta,
        area.isAcceptableOrUnknown(data['area']!, _areaMeta),
      );
    } else if (isInserting) {
      context.missing(_areaMeta);
    }
    if (data.containsKey('blood_type')) {
      context.handle(
        _bloodTypeMeta,
        bloodType.isAcceptableOrUnknown(data['blood_type']!, _bloodTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_bloodTypeMeta);
    }
    if (data.containsKey('last_donation')) {
      context.handle(
        _lastDonationMeta,
        lastDonation.isAcceptableOrUnknown(
          data['last_donation']!,
          _lastDonationMeta,
        ),
      );
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('is_available')) {
      context.handle(
        _isAvailableMeta,
        isAvailable.isAcceptableOrUnknown(
          data['is_available']!,
          _isAvailableMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isAvailableMeta);
    }
    if (data.containsKey('is_visible')) {
      context.handle(
        _isVisibleMeta,
        isVisible.isAcceptableOrUnknown(data['is_visible']!, _isVisibleMeta),
      );
    } else if (isInserting) {
      context.missing(_isVisibleMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedDonorProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedDonorProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      area: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area'],
      )!,
      bloodType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blood_type'],
      )!,
      lastDonation: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_donation'],
      ),
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      isAvailable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_available'],
      )!,
      isVisible: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_visible'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $CachedDonorProfilesTable createAlias(String alias) {
    return $CachedDonorProfilesTable(attachedDatabase, alias);
  }
}

class CachedDonorProfile extends DataClass
    implements Insertable<CachedDonorProfile> {
  final String id;
  final String userId;
  final String area;
  final String bloodType;
  final DateTime? lastDonation;
  final double latitude;
  final double longitude;
  final bool isAvailable;
  final bool isVisible;
  final DateTime updatedAt;
  final DateTime cachedAt;
  const CachedDonorProfile({
    required this.id,
    required this.userId,
    required this.area,
    required this.bloodType,
    this.lastDonation,
    required this.latitude,
    required this.longitude,
    required this.isAvailable,
    required this.isVisible,
    required this.updatedAt,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['area'] = Variable<String>(area);
    map['blood_type'] = Variable<String>(bloodType);
    if (!nullToAbsent || lastDonation != null) {
      map['last_donation'] = Variable<DateTime>(lastDonation);
    }
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['is_available'] = Variable<bool>(isAvailable);
    map['is_visible'] = Variable<bool>(isVisible);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedDonorProfilesCompanion toCompanion(bool nullToAbsent) {
    return CachedDonorProfilesCompanion(
      id: Value(id),
      userId: Value(userId),
      area: Value(area),
      bloodType: Value(bloodType),
      lastDonation: lastDonation == null && nullToAbsent
          ? const Value.absent()
          : Value(lastDonation),
      latitude: Value(latitude),
      longitude: Value(longitude),
      isAvailable: Value(isAvailable),
      isVisible: Value(isVisible),
      updatedAt: Value(updatedAt),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedDonorProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedDonorProfile(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      area: serializer.fromJson<String>(json['area']),
      bloodType: serializer.fromJson<String>(json['bloodType']),
      lastDonation: serializer.fromJson<DateTime?>(json['lastDonation']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      isAvailable: serializer.fromJson<bool>(json['isAvailable']),
      isVisible: serializer.fromJson<bool>(json['isVisible']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'area': serializer.toJson<String>(area),
      'bloodType': serializer.toJson<String>(bloodType),
      'lastDonation': serializer.toJson<DateTime?>(lastDonation),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'isAvailable': serializer.toJson<bool>(isAvailable),
      'isVisible': serializer.toJson<bool>(isVisible),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedDonorProfile copyWith({
    String? id,
    String? userId,
    String? area,
    String? bloodType,
    Value<DateTime?> lastDonation = const Value.absent(),
    double? latitude,
    double? longitude,
    bool? isAvailable,
    bool? isVisible,
    DateTime? updatedAt,
    DateTime? cachedAt,
  }) => CachedDonorProfile(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    area: area ?? this.area,
    bloodType: bloodType ?? this.bloodType,
    lastDonation: lastDonation.present ? lastDonation.value : this.lastDonation,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    isAvailable: isAvailable ?? this.isAvailable,
    isVisible: isVisible ?? this.isVisible,
    updatedAt: updatedAt ?? this.updatedAt,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  CachedDonorProfile copyWithCompanion(CachedDonorProfilesCompanion data) {
    return CachedDonorProfile(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      area: data.area.present ? data.area.value : this.area,
      bloodType: data.bloodType.present ? data.bloodType.value : this.bloodType,
      lastDonation: data.lastDonation.present
          ? data.lastDonation.value
          : this.lastDonation,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      isAvailable: data.isAvailable.present
          ? data.isAvailable.value
          : this.isAvailable,
      isVisible: data.isVisible.present ? data.isVisible.value : this.isVisible,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedDonorProfile(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('area: $area, ')
          ..write('bloodType: $bloodType, ')
          ..write('lastDonation: $lastDonation, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('isAvailable: $isAvailable, ')
          ..write('isVisible: $isVisible, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    area,
    bloodType,
    lastDonation,
    latitude,
    longitude,
    isAvailable,
    isVisible,
    updatedAt,
    cachedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedDonorProfile &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.area == this.area &&
          other.bloodType == this.bloodType &&
          other.lastDonation == this.lastDonation &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.isAvailable == this.isAvailable &&
          other.isVisible == this.isVisible &&
          other.updatedAt == this.updatedAt &&
          other.cachedAt == this.cachedAt);
}

class CachedDonorProfilesCompanion extends UpdateCompanion<CachedDonorProfile> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> area;
  final Value<String> bloodType;
  final Value<DateTime?> lastDonation;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<bool> isAvailable;
  final Value<bool> isVisible;
  final Value<DateTime> updatedAt;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedDonorProfilesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.area = const Value.absent(),
    this.bloodType = const Value.absent(),
    this.lastDonation = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.isAvailable = const Value.absent(),
    this.isVisible = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedDonorProfilesCompanion.insert({
    required String id,
    required String userId,
    required String area,
    required String bloodType,
    this.lastDonation = const Value.absent(),
    required double latitude,
    required double longitude,
    required bool isAvailable,
    required bool isVisible,
    required DateTime updatedAt,
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       area = Value(area),
       bloodType = Value(bloodType),
       latitude = Value(latitude),
       longitude = Value(longitude),
       isAvailable = Value(isAvailable),
       isVisible = Value(isVisible),
       updatedAt = Value(updatedAt),
       cachedAt = Value(cachedAt);
  static Insertable<CachedDonorProfile> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? area,
    Expression<String>? bloodType,
    Expression<DateTime>? lastDonation,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<bool>? isAvailable,
    Expression<bool>? isVisible,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (area != null) 'area': area,
      if (bloodType != null) 'blood_type': bloodType,
      if (lastDonation != null) 'last_donation': lastDonation,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (isAvailable != null) 'is_available': isAvailable,
      if (isVisible != null) 'is_visible': isVisible,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedDonorProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? area,
    Value<String>? bloodType,
    Value<DateTime?>? lastDonation,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<bool>? isAvailable,
    Value<bool>? isVisible,
    Value<DateTime>? updatedAt,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return CachedDonorProfilesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      area: area ?? this.area,
      bloodType: bloodType ?? this.bloodType,
      lastDonation: lastDonation ?? this.lastDonation,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isAvailable: isAvailable ?? this.isAvailable,
      isVisible: isVisible ?? this.isVisible,
      updatedAt: updatedAt ?? this.updatedAt,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (area.present) {
      map['area'] = Variable<String>(area.value);
    }
    if (bloodType.present) {
      map['blood_type'] = Variable<String>(bloodType.value);
    }
    if (lastDonation.present) {
      map['last_donation'] = Variable<DateTime>(lastDonation.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (isAvailable.present) {
      map['is_available'] = Variable<bool>(isAvailable.value);
    }
    if (isVisible.present) {
      map['is_visible'] = Variable<bool>(isVisible.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedDonorProfilesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('area: $area, ')
          ..write('bloodType: $bloodType, ')
          ..write('lastDonation: $lastDonation, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('isAvailable: $isAvailable, ')
          ..write('isVisible: $isVisible, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedBloodRequestsTable cachedBloodRequests =
      $CachedBloodRequestsTable(this);
  late final $CachedDonorProfilesTable cachedDonorProfiles =
      $CachedDonorProfilesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cachedBloodRequests,
    cachedDonorProfiles,
  ];
}

typedef $$CachedBloodRequestsTableCreateCompanionBuilder =
    CachedBloodRequestsCompanion Function({
      required String id,
      required String requesterId,
      required String hospital,
      Value<String> area,
      required String bloodTypeNeeded,
      required int unitsNeeded,
      required double latitude,
      required double longitude,
      required String urgency,
      required String status,
      required DateTime createdAt,
      required DateTime cachedAt,
      Value<int> rowid,
    });
typedef $$CachedBloodRequestsTableUpdateCompanionBuilder =
    CachedBloodRequestsCompanion Function({
      Value<String> id,
      Value<String> requesterId,
      Value<String> hospital,
      Value<String> area,
      Value<String> bloodTypeNeeded,
      Value<int> unitsNeeded,
      Value<double> latitude,
      Value<double> longitude,
      Value<String> urgency,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$CachedBloodRequestsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedBloodRequestsTable> {
  $$CachedBloodRequestsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requesterId => $composableBuilder(
    column: $table.requesterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hospital => $composableBuilder(
    column: $table.hospital,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get area => $composableBuilder(
    column: $table.area,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bloodTypeNeeded => $composableBuilder(
    column: $table.bloodTypeNeeded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitsNeeded => $composableBuilder(
    column: $table.unitsNeeded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get urgency => $composableBuilder(
    column: $table.urgency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedBloodRequestsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedBloodRequestsTable> {
  $$CachedBloodRequestsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requesterId => $composableBuilder(
    column: $table.requesterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hospital => $composableBuilder(
    column: $table.hospital,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get area => $composableBuilder(
    column: $table.area,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bloodTypeNeeded => $composableBuilder(
    column: $table.bloodTypeNeeded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitsNeeded => $composableBuilder(
    column: $table.unitsNeeded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get urgency => $composableBuilder(
    column: $table.urgency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedBloodRequestsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedBloodRequestsTable> {
  $$CachedBloodRequestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get requesterId => $composableBuilder(
    column: $table.requesterId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hospital =>
      $composableBuilder(column: $table.hospital, builder: (column) => column);

  GeneratedColumn<String> get area =>
      $composableBuilder(column: $table.area, builder: (column) => column);

  GeneratedColumn<String> get bloodTypeNeeded => $composableBuilder(
    column: $table.bloodTypeNeeded,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unitsNeeded => $composableBuilder(
    column: $table.unitsNeeded,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<String> get urgency =>
      $composableBuilder(column: $table.urgency, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedBloodRequestsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedBloodRequestsTable,
          CachedBloodRequest,
          $$CachedBloodRequestsTableFilterComposer,
          $$CachedBloodRequestsTableOrderingComposer,
          $$CachedBloodRequestsTableAnnotationComposer,
          $$CachedBloodRequestsTableCreateCompanionBuilder,
          $$CachedBloodRequestsTableUpdateCompanionBuilder,
          (
            CachedBloodRequest,
            BaseReferences<
              _$AppDatabase,
              $CachedBloodRequestsTable,
              CachedBloodRequest
            >,
          ),
          CachedBloodRequest,
          PrefetchHooks Function()
        > {
  $$CachedBloodRequestsTableTableManager(
    _$AppDatabase db,
    $CachedBloodRequestsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedBloodRequestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedBloodRequestsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedBloodRequestsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> requesterId = const Value.absent(),
                Value<String> hospital = const Value.absent(),
                Value<String> area = const Value.absent(),
                Value<String> bloodTypeNeeded = const Value.absent(),
                Value<int> unitsNeeded = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<String> urgency = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedBloodRequestsCompanion(
                id: id,
                requesterId: requesterId,
                hospital: hospital,
                area: area,
                bloodTypeNeeded: bloodTypeNeeded,
                unitsNeeded: unitsNeeded,
                latitude: latitude,
                longitude: longitude,
                urgency: urgency,
                status: status,
                createdAt: createdAt,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String requesterId,
                required String hospital,
                Value<String> area = const Value.absent(),
                required String bloodTypeNeeded,
                required int unitsNeeded,
                required double latitude,
                required double longitude,
                required String urgency,
                required String status,
                required DateTime createdAt,
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedBloodRequestsCompanion.insert(
                id: id,
                requesterId: requesterId,
                hospital: hospital,
                area: area,
                bloodTypeNeeded: bloodTypeNeeded,
                unitsNeeded: unitsNeeded,
                latitude: latitude,
                longitude: longitude,
                urgency: urgency,
                status: status,
                createdAt: createdAt,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedBloodRequestsTable, CachedBloodRequest>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedBloodRequestsTable,
                    CachedBloodRequest
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedBloodRequestsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedBloodRequestsTable,
      CachedBloodRequest,
      $$CachedBloodRequestsTableFilterComposer,
      $$CachedBloodRequestsTableOrderingComposer,
      $$CachedBloodRequestsTableAnnotationComposer,
      $$CachedBloodRequestsTableCreateCompanionBuilder,
      $$CachedBloodRequestsTableUpdateCompanionBuilder,
      (
        CachedBloodRequest,
        BaseReferences<
          _$AppDatabase,
          $CachedBloodRequestsTable,
          CachedBloodRequest
        >,
      ),
      CachedBloodRequest,
      PrefetchHooks Function()
    >;
typedef $$CachedDonorProfilesTableCreateCompanionBuilder =
    CachedDonorProfilesCompanion Function({
      required String id,
      required String userId,
      required String area,
      required String bloodType,
      Value<DateTime?> lastDonation,
      required double latitude,
      required double longitude,
      required bool isAvailable,
      required bool isVisible,
      required DateTime updatedAt,
      required DateTime cachedAt,
      Value<int> rowid,
    });
typedef $$CachedDonorProfilesTableUpdateCompanionBuilder =
    CachedDonorProfilesCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> area,
      Value<String> bloodType,
      Value<DateTime?> lastDonation,
      Value<double> latitude,
      Value<double> longitude,
      Value<bool> isAvailable,
      Value<bool> isVisible,
      Value<DateTime> updatedAt,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$CachedDonorProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedDonorProfilesTable> {
  $$CachedDonorProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get area => $composableBuilder(
    column: $table.area,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bloodType => $composableBuilder(
    column: $table.bloodType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastDonation => $composableBuilder(
    column: $table.lastDonation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVisible => $composableBuilder(
    column: $table.isVisible,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedDonorProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedDonorProfilesTable> {
  $$CachedDonorProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get area => $composableBuilder(
    column: $table.area,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bloodType => $composableBuilder(
    column: $table.bloodType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastDonation => $composableBuilder(
    column: $table.lastDonation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVisible => $composableBuilder(
    column: $table.isVisible,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedDonorProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedDonorProfilesTable> {
  $$CachedDonorProfilesTableAnnotationComposer({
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

  GeneratedColumn<String> get area =>
      $composableBuilder(column: $table.area, builder: (column) => column);

  GeneratedColumn<String> get bloodType =>
      $composableBuilder(column: $table.bloodType, builder: (column) => column);

  GeneratedColumn<DateTime> get lastDonation => $composableBuilder(
    column: $table.lastDonation,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isVisible =>
      $composableBuilder(column: $table.isVisible, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedDonorProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedDonorProfilesTable,
          CachedDonorProfile,
          $$CachedDonorProfilesTableFilterComposer,
          $$CachedDonorProfilesTableOrderingComposer,
          $$CachedDonorProfilesTableAnnotationComposer,
          $$CachedDonorProfilesTableCreateCompanionBuilder,
          $$CachedDonorProfilesTableUpdateCompanionBuilder,
          (
            CachedDonorProfile,
            BaseReferences<
              _$AppDatabase,
              $CachedDonorProfilesTable,
              CachedDonorProfile
            >,
          ),
          CachedDonorProfile,
          PrefetchHooks Function()
        > {
  $$CachedDonorProfilesTableTableManager(
    _$AppDatabase db,
    $CachedDonorProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedDonorProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedDonorProfilesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedDonorProfilesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> area = const Value.absent(),
                Value<String> bloodType = const Value.absent(),
                Value<DateTime?> lastDonation = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
                Value<bool> isVisible = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedDonorProfilesCompanion(
                id: id,
                userId: userId,
                area: area,
                bloodType: bloodType,
                lastDonation: lastDonation,
                latitude: latitude,
                longitude: longitude,
                isAvailable: isAvailable,
                isVisible: isVisible,
                updatedAt: updatedAt,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String area,
                required String bloodType,
                Value<DateTime?> lastDonation = const Value.absent(),
                required double latitude,
                required double longitude,
                required bool isAvailable,
                required bool isVisible,
                required DateTime updatedAt,
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedDonorProfilesCompanion.insert(
                id: id,
                userId: userId,
                area: area,
                bloodType: bloodType,
                lastDonation: lastDonation,
                latitude: latitude,
                longitude: longitude,
                isAvailable: isAvailable,
                isVisible: isVisible,
                updatedAt: updatedAt,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedDonorProfilesTable, CachedDonorProfile>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedDonorProfilesTable,
                    CachedDonorProfile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedDonorProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedDonorProfilesTable,
      CachedDonorProfile,
      $$CachedDonorProfilesTableFilterComposer,
      $$CachedDonorProfilesTableOrderingComposer,
      $$CachedDonorProfilesTableAnnotationComposer,
      $$CachedDonorProfilesTableCreateCompanionBuilder,
      $$CachedDonorProfilesTableUpdateCompanionBuilder,
      (
        CachedDonorProfile,
        BaseReferences<
          _$AppDatabase,
          $CachedDonorProfilesTable,
          CachedDonorProfile
        >,
      ),
      CachedDonorProfile,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedBloodRequestsTableTableManager get cachedBloodRequests =>
      $$CachedBloodRequestsTableTableManager(_db, _db.cachedBloodRequests);
  $$CachedDonorProfilesTableTableManager get cachedDonorProfiles =>
      $$CachedDonorProfilesTableTableManager(_db, _db.cachedDonorProfiles);
}

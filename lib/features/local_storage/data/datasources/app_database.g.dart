// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TrustedNodesTable extends TrustedNodes
    with TableInfo<$TrustedNodesTable, TrustedNodeData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrustedNodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nodeNameMeta = const VerificationMeta(
    'nodeName',
  );
  @override
  late final GeneratedColumn<String> nodeName = GeneratedColumn<String>(
    'node_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ipAddressMeta = const VerificationMeta(
    'ipAddress',
  );
  @override
  late final GeneratedColumn<String> ipAddress = GeneratedColumn<String>(
    'ip_address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('edgeNode'),
  );
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta(
    'lastSeenAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSeenAt = GeneratedColumn<DateTime>(
    'last_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isAuthorizedMeta = const VerificationMeta(
    'isAuthorized',
  );
  @override
  late final GeneratedColumn<bool> isAuthorized = GeneratedColumn<bool>(
    'is_authorized',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_authorized" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deviceId,
    nodeName,
    ipAddress,
    role,
    lastSeenAt,
    isAuthorized,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trusted_nodes';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrustedNodeData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('node_name')) {
      context.handle(
        _nodeNameMeta,
        nodeName.isAcceptableOrUnknown(data['node_name']!, _nodeNameMeta),
      );
    } else if (isInserting) {
      context.missing(_nodeNameMeta);
    }
    if (data.containsKey('ip_address')) {
      context.handle(
        _ipAddressMeta,
        ipAddress.isAcceptableOrUnknown(data['ip_address']!, _ipAddressMeta),
      );
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('last_seen_at')) {
      context.handle(
        _lastSeenAtMeta,
        lastSeenAt.isAcceptableOrUnknown(
          data['last_seen_at']!,
          _lastSeenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSeenAtMeta);
    }
    if (data.containsKey('is_authorized')) {
      context.handle(
        _isAuthorizedMeta,
        isAuthorized.isAcceptableOrUnknown(
          data['is_authorized']!,
          _isAuthorizedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrustedNodeData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrustedNodeData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      nodeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_name'],
      )!,
      ipAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ip_address'],
      ),
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      lastSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_seen_at'],
      )!,
      isAuthorized: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_authorized'],
      )!,
    );
  }

  @override
  $TrustedNodesTable createAlias(String alias) {
    return $TrustedNodesTable(attachedDatabase, alias);
  }
}

class TrustedNodeData extends DataClass implements Insertable<TrustedNodeData> {
  final String id;
  final String deviceId;
  final String nodeName;
  final String? ipAddress;
  final String role;
  final DateTime lastSeenAt;
  final bool isAuthorized;
  const TrustedNodeData({
    required this.id,
    required this.deviceId,
    required this.nodeName,
    this.ipAddress,
    required this.role,
    required this.lastSeenAt,
    required this.isAuthorized,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['device_id'] = Variable<String>(deviceId);
    map['node_name'] = Variable<String>(nodeName);
    if (!nullToAbsent || ipAddress != null) {
      map['ip_address'] = Variable<String>(ipAddress);
    }
    map['role'] = Variable<String>(role);
    map['last_seen_at'] = Variable<DateTime>(lastSeenAt);
    map['is_authorized'] = Variable<bool>(isAuthorized);
    return map;
  }

  TrustedNodesCompanion toCompanion(bool nullToAbsent) {
    return TrustedNodesCompanion(
      id: Value(id),
      deviceId: Value(deviceId),
      nodeName: Value(nodeName),
      ipAddress: ipAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(ipAddress),
      role: Value(role),
      lastSeenAt: Value(lastSeenAt),
      isAuthorized: Value(isAuthorized),
    );
  }

  factory TrustedNodeData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrustedNodeData(
      id: serializer.fromJson<String>(json['id']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      nodeName: serializer.fromJson<String>(json['nodeName']),
      ipAddress: serializer.fromJson<String?>(json['ipAddress']),
      role: serializer.fromJson<String>(json['role']),
      lastSeenAt: serializer.fromJson<DateTime>(json['lastSeenAt']),
      isAuthorized: serializer.fromJson<bool>(json['isAuthorized']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deviceId': serializer.toJson<String>(deviceId),
      'nodeName': serializer.toJson<String>(nodeName),
      'ipAddress': serializer.toJson<String?>(ipAddress),
      'role': serializer.toJson<String>(role),
      'lastSeenAt': serializer.toJson<DateTime>(lastSeenAt),
      'isAuthorized': serializer.toJson<bool>(isAuthorized),
    };
  }

  TrustedNodeData copyWith({
    String? id,
    String? deviceId,
    String? nodeName,
    Value<String?> ipAddress = const Value.absent(),
    String? role,
    DateTime? lastSeenAt,
    bool? isAuthorized,
  }) => TrustedNodeData(
    id: id ?? this.id,
    deviceId: deviceId ?? this.deviceId,
    nodeName: nodeName ?? this.nodeName,
    ipAddress: ipAddress.present ? ipAddress.value : this.ipAddress,
    role: role ?? this.role,
    lastSeenAt: lastSeenAt ?? this.lastSeenAt,
    isAuthorized: isAuthorized ?? this.isAuthorized,
  );
  TrustedNodeData copyWithCompanion(TrustedNodesCompanion data) {
    return TrustedNodeData(
      id: data.id.present ? data.id.value : this.id,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      nodeName: data.nodeName.present ? data.nodeName.value : this.nodeName,
      ipAddress: data.ipAddress.present ? data.ipAddress.value : this.ipAddress,
      role: data.role.present ? data.role.value : this.role,
      lastSeenAt: data.lastSeenAt.present
          ? data.lastSeenAt.value
          : this.lastSeenAt,
      isAuthorized: data.isAuthorized.present
          ? data.isAuthorized.value
          : this.isAuthorized,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrustedNodeData(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('nodeName: $nodeName, ')
          ..write('ipAddress: $ipAddress, ')
          ..write('role: $role, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('isAuthorized: $isAuthorized')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deviceId,
    nodeName,
    ipAddress,
    role,
    lastSeenAt,
    isAuthorized,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrustedNodeData &&
          other.id == this.id &&
          other.deviceId == this.deviceId &&
          other.nodeName == this.nodeName &&
          other.ipAddress == this.ipAddress &&
          other.role == this.role &&
          other.lastSeenAt == this.lastSeenAt &&
          other.isAuthorized == this.isAuthorized);
}

class TrustedNodesCompanion extends UpdateCompanion<TrustedNodeData> {
  final Value<String> id;
  final Value<String> deviceId;
  final Value<String> nodeName;
  final Value<String?> ipAddress;
  final Value<String> role;
  final Value<DateTime> lastSeenAt;
  final Value<bool> isAuthorized;
  final Value<int> rowid;
  const TrustedNodesCompanion({
    this.id = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.nodeName = const Value.absent(),
    this.ipAddress = const Value.absent(),
    this.role = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.isAuthorized = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrustedNodesCompanion.insert({
    required String id,
    required String deviceId,
    required String nodeName,
    this.ipAddress = const Value.absent(),
    this.role = const Value.absent(),
    required DateTime lastSeenAt,
    this.isAuthorized = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       deviceId = Value(deviceId),
       nodeName = Value(nodeName),
       lastSeenAt = Value(lastSeenAt);
  static Insertable<TrustedNodeData> custom({
    Expression<String>? id,
    Expression<String>? deviceId,
    Expression<String>? nodeName,
    Expression<String>? ipAddress,
    Expression<String>? role,
    Expression<DateTime>? lastSeenAt,
    Expression<bool>? isAuthorized,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deviceId != null) 'device_id': deviceId,
      if (nodeName != null) 'node_name': nodeName,
      if (ipAddress != null) 'ip_address': ipAddress,
      if (role != null) 'role': role,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
      if (isAuthorized != null) 'is_authorized': isAuthorized,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrustedNodesCompanion copyWith({
    Value<String>? id,
    Value<String>? deviceId,
    Value<String>? nodeName,
    Value<String?>? ipAddress,
    Value<String>? role,
    Value<DateTime>? lastSeenAt,
    Value<bool>? isAuthorized,
    Value<int>? rowid,
  }) {
    return TrustedNodesCompanion(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      nodeName: nodeName ?? this.nodeName,
      ipAddress: ipAddress ?? this.ipAddress,
      role: role ?? this.role,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      isAuthorized: isAuthorized ?? this.isAuthorized,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (nodeName.present) {
      map['node_name'] = Variable<String>(nodeName.value);
    }
    if (ipAddress.present) {
      map['ip_address'] = Variable<String>(ipAddress.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<DateTime>(lastSeenAt.value);
    }
    if (isAuthorized.present) {
      map['is_authorized'] = Variable<bool>(isAuthorized.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrustedNodesCompanion(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('nodeName: $nodeName, ')
          ..write('ipAddress: $ipAddress, ')
          ..write('role: $role, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('isAuthorized: $isAuthorized, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EvidenceLogsTable extends EvidenceLogs
    with TableInfo<$EvidenceLogsTable, EvidenceLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EvidenceLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nodeIdMeta = const VerificationMeta('nodeId');
  @override
  late final GeneratedColumn<String> nodeId = GeneratedColumn<String>(
    'node_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileSizeMeta = const VerificationMeta(
    'fileSize',
  );
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
    'file_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _mediaTypeMeta = const VerificationMeta(
    'mediaType',
  );
  @override
  late final GeneratedColumn<String> mediaType = GeneratedColumn<String>(
    'media_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256HashMeta = const VerificationMeta(
    'sha256Hash',
  );
  @override
  late final GeneratedColumn<String> sha256Hash = GeneratedColumn<String>(
    'sha256_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nodeId,
    timestamp,
    filePath,
    fileSize,
    mediaType,
    sha256Hash,
    isSynced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'evidence_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<EvidenceLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('node_id')) {
      context.handle(
        _nodeIdMeta,
        nodeId.isAcceptableOrUnknown(data['node_id']!, _nodeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_nodeIdMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('file_size')) {
      context.handle(
        _fileSizeMeta,
        fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta),
      );
    }
    if (data.containsKey('media_type')) {
      context.handle(
        _mediaTypeMeta,
        mediaType.isAcceptableOrUnknown(data['media_type']!, _mediaTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaTypeMeta);
    }
    if (data.containsKey('sha256_hash')) {
      context.handle(
        _sha256HashMeta,
        sha256Hash.isAcceptableOrUnknown(data['sha256_hash']!, _sha256HashMeta),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EvidenceLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EvidenceLogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      )!,
      mediaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_type'],
      )!,
      sha256Hash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256_hash'],
      ),
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
    );
  }

  @override
  $EvidenceLogsTable createAlias(String alias) {
    return $EvidenceLogsTable(attachedDatabase, alias);
  }
}

class EvidenceLogData extends DataClass implements Insertable<EvidenceLogData> {
  final String id;
  final String nodeId;
  final DateTime timestamp;
  final String filePath;
  final int fileSize;
  final String mediaType;
  final String? sha256Hash;
  final bool isSynced;
  const EvidenceLogData({
    required this.id,
    required this.nodeId,
    required this.timestamp,
    required this.filePath,
    required this.fileSize,
    required this.mediaType,
    this.sha256Hash,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['node_id'] = Variable<String>(nodeId);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['file_path'] = Variable<String>(filePath);
    map['file_size'] = Variable<int>(fileSize);
    map['media_type'] = Variable<String>(mediaType);
    if (!nullToAbsent || sha256Hash != null) {
      map['sha256_hash'] = Variable<String>(sha256Hash);
    }
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  EvidenceLogsCompanion toCompanion(bool nullToAbsent) {
    return EvidenceLogsCompanion(
      id: Value(id),
      nodeId: Value(nodeId),
      timestamp: Value(timestamp),
      filePath: Value(filePath),
      fileSize: Value(fileSize),
      mediaType: Value(mediaType),
      sha256Hash: sha256Hash == null && nullToAbsent
          ? const Value.absent()
          : Value(sha256Hash),
      isSynced: Value(isSynced),
    );
  }

  factory EvidenceLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EvidenceLogData(
      id: serializer.fromJson<String>(json['id']),
      nodeId: serializer.fromJson<String>(json['nodeId']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      filePath: serializer.fromJson<String>(json['filePath']),
      fileSize: serializer.fromJson<int>(json['fileSize']),
      mediaType: serializer.fromJson<String>(json['mediaType']),
      sha256Hash: serializer.fromJson<String?>(json['sha256Hash']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nodeId': serializer.toJson<String>(nodeId),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'filePath': serializer.toJson<String>(filePath),
      'fileSize': serializer.toJson<int>(fileSize),
      'mediaType': serializer.toJson<String>(mediaType),
      'sha256Hash': serializer.toJson<String?>(sha256Hash),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  EvidenceLogData copyWith({
    String? id,
    String? nodeId,
    DateTime? timestamp,
    String? filePath,
    int? fileSize,
    String? mediaType,
    Value<String?> sha256Hash = const Value.absent(),
    bool? isSynced,
  }) => EvidenceLogData(
    id: id ?? this.id,
    nodeId: nodeId ?? this.nodeId,
    timestamp: timestamp ?? this.timestamp,
    filePath: filePath ?? this.filePath,
    fileSize: fileSize ?? this.fileSize,
    mediaType: mediaType ?? this.mediaType,
    sha256Hash: sha256Hash.present ? sha256Hash.value : this.sha256Hash,
    isSynced: isSynced ?? this.isSynced,
  );
  EvidenceLogData copyWithCompanion(EvidenceLogsCompanion data) {
    return EvidenceLogData(
      id: data.id.present ? data.id.value : this.id,
      nodeId: data.nodeId.present ? data.nodeId.value : this.nodeId,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      mediaType: data.mediaType.present ? data.mediaType.value : this.mediaType,
      sha256Hash: data.sha256Hash.present
          ? data.sha256Hash.value
          : this.sha256Hash,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EvidenceLogData(')
          ..write('id: $id, ')
          ..write('nodeId: $nodeId, ')
          ..write('timestamp: $timestamp, ')
          ..write('filePath: $filePath, ')
          ..write('fileSize: $fileSize, ')
          ..write('mediaType: $mediaType, ')
          ..write('sha256Hash: $sha256Hash, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nodeId,
    timestamp,
    filePath,
    fileSize,
    mediaType,
    sha256Hash,
    isSynced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EvidenceLogData &&
          other.id == this.id &&
          other.nodeId == this.nodeId &&
          other.timestamp == this.timestamp &&
          other.filePath == this.filePath &&
          other.fileSize == this.fileSize &&
          other.mediaType == this.mediaType &&
          other.sha256Hash == this.sha256Hash &&
          other.isSynced == this.isSynced);
}

class EvidenceLogsCompanion extends UpdateCompanion<EvidenceLogData> {
  final Value<String> id;
  final Value<String> nodeId;
  final Value<DateTime> timestamp;
  final Value<String> filePath;
  final Value<int> fileSize;
  final Value<String> mediaType;
  final Value<String?> sha256Hash;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const EvidenceLogsCompanion({
    this.id = const Value.absent(),
    this.nodeId = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.filePath = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.sha256Hash = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EvidenceLogsCompanion.insert({
    required String id,
    required String nodeId,
    required DateTime timestamp,
    required String filePath,
    this.fileSize = const Value.absent(),
    required String mediaType,
    this.sha256Hash = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nodeId = Value(nodeId),
       timestamp = Value(timestamp),
       filePath = Value(filePath),
       mediaType = Value(mediaType);
  static Insertable<EvidenceLogData> custom({
    Expression<String>? id,
    Expression<String>? nodeId,
    Expression<DateTime>? timestamp,
    Expression<String>? filePath,
    Expression<int>? fileSize,
    Expression<String>? mediaType,
    Expression<String>? sha256Hash,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nodeId != null) 'node_id': nodeId,
      if (timestamp != null) 'timestamp': timestamp,
      if (filePath != null) 'file_path': filePath,
      if (fileSize != null) 'file_size': fileSize,
      if (mediaType != null) 'media_type': mediaType,
      if (sha256Hash != null) 'sha256_hash': sha256Hash,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EvidenceLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? nodeId,
    Value<DateTime>? timestamp,
    Value<String>? filePath,
    Value<int>? fileSize,
    Value<String>? mediaType,
    Value<String?>? sha256Hash,
    Value<bool>? isSynced,
    Value<int>? rowid,
  }) {
    return EvidenceLogsCompanion(
      id: id ?? this.id,
      nodeId: nodeId ?? this.nodeId,
      timestamp: timestamp ?? this.timestamp,
      filePath: filePath ?? this.filePath,
      fileSize: fileSize ?? this.fileSize,
      mediaType: mediaType ?? this.mediaType,
      sha256Hash: sha256Hash ?? this.sha256Hash,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nodeId.present) {
      map['node_id'] = Variable<String>(nodeId.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (mediaType.present) {
      map['media_type'] = Variable<String>(mediaType.value);
    }
    if (sha256Hash.present) {
      map['sha256_hash'] = Variable<String>(sha256Hash.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EvidenceLogsCompanion(')
          ..write('id: $id, ')
          ..write('nodeId: $nodeId, ')
          ..write('timestamp: $timestamp, ')
          ..write('filePath: $filePath, ')
          ..write('fileSize: $fileSize, ')
          ..write('mediaType: $mediaType, ')
          ..write('sha256Hash: $sha256Hash, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AuditEventsTable extends AuditEvents
    with TableInfo<$AuditEventsTable, AuditEventData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuditEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _severityMeta = const VerificationMeta(
    'severity',
  );
  @override
  late final GeneratedColumn<String> severity = GeneratedColumn<String>(
    'severity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('INFO'),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metadataJsonMeta = const VerificationMeta(
    'metadataJson',
  );
  @override
  late final GeneratedColumn<String> metadataJson = GeneratedColumn<String>(
    'metadata_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    timestamp,
    eventType,
    severity,
    description,
    metadataJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audit_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuditEventData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('severity')) {
      context.handle(
        _severityMeta,
        severity.isAcceptableOrUnknown(data['severity']!, _severityMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('metadata_json')) {
      context.handle(
        _metadataJsonMeta,
        metadataJson.isAcceptableOrUnknown(
          data['metadata_json']!,
          _metadataJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuditEventData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuditEventData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      severity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}severity'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      metadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metadata_json'],
      ),
    );
  }

  @override
  $AuditEventsTable createAlias(String alias) {
    return $AuditEventsTable(attachedDatabase, alias);
  }
}

class AuditEventData extends DataClass implements Insertable<AuditEventData> {
  final String id;
  final DateTime timestamp;
  final String eventType;
  final String severity;
  final String description;
  final String? metadataJson;
  const AuditEventData({
    required this.id,
    required this.timestamp,
    required this.eventType,
    required this.severity,
    required this.description,
    this.metadataJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['event_type'] = Variable<String>(eventType);
    map['severity'] = Variable<String>(severity);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || metadataJson != null) {
      map['metadata_json'] = Variable<String>(metadataJson);
    }
    return map;
  }

  AuditEventsCompanion toCompanion(bool nullToAbsent) {
    return AuditEventsCompanion(
      id: Value(id),
      timestamp: Value(timestamp),
      eventType: Value(eventType),
      severity: Value(severity),
      description: Value(description),
      metadataJson: metadataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(metadataJson),
    );
  }

  factory AuditEventData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuditEventData(
      id: serializer.fromJson<String>(json['id']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      eventType: serializer.fromJson<String>(json['eventType']),
      severity: serializer.fromJson<String>(json['severity']),
      description: serializer.fromJson<String>(json['description']),
      metadataJson: serializer.fromJson<String?>(json['metadataJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'eventType': serializer.toJson<String>(eventType),
      'severity': serializer.toJson<String>(severity),
      'description': serializer.toJson<String>(description),
      'metadataJson': serializer.toJson<String?>(metadataJson),
    };
  }

  AuditEventData copyWith({
    String? id,
    DateTime? timestamp,
    String? eventType,
    String? severity,
    String? description,
    Value<String?> metadataJson = const Value.absent(),
  }) => AuditEventData(
    id: id ?? this.id,
    timestamp: timestamp ?? this.timestamp,
    eventType: eventType ?? this.eventType,
    severity: severity ?? this.severity,
    description: description ?? this.description,
    metadataJson: metadataJson.present ? metadataJson.value : this.metadataJson,
  );
  AuditEventData copyWithCompanion(AuditEventsCompanion data) {
    return AuditEventData(
      id: data.id.present ? data.id.value : this.id,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      severity: data.severity.present ? data.severity.value : this.severity,
      description: data.description.present
          ? data.description.value
          : this.description,
      metadataJson: data.metadataJson.present
          ? data.metadataJson.value
          : this.metadataJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuditEventData(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('eventType: $eventType, ')
          ..write('severity: $severity, ')
          ..write('description: $description, ')
          ..write('metadataJson: $metadataJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    timestamp,
    eventType,
    severity,
    description,
    metadataJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuditEventData &&
          other.id == this.id &&
          other.timestamp == this.timestamp &&
          other.eventType == this.eventType &&
          other.severity == this.severity &&
          other.description == this.description &&
          other.metadataJson == this.metadataJson);
}

class AuditEventsCompanion extends UpdateCompanion<AuditEventData> {
  final Value<String> id;
  final Value<DateTime> timestamp;
  final Value<String> eventType;
  final Value<String> severity;
  final Value<String> description;
  final Value<String?> metadataJson;
  final Value<int> rowid;
  const AuditEventsCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.eventType = const Value.absent(),
    this.severity = const Value.absent(),
    this.description = const Value.absent(),
    this.metadataJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AuditEventsCompanion.insert({
    required String id,
    required DateTime timestamp,
    required String eventType,
    this.severity = const Value.absent(),
    required String description,
    this.metadataJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       timestamp = Value(timestamp),
       eventType = Value(eventType),
       description = Value(description);
  static Insertable<AuditEventData> custom({
    Expression<String>? id,
    Expression<DateTime>? timestamp,
    Expression<String>? eventType,
    Expression<String>? severity,
    Expression<String>? description,
    Expression<String>? metadataJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestamp != null) 'timestamp': timestamp,
      if (eventType != null) 'event_type': eventType,
      if (severity != null) 'severity': severity,
      if (description != null) 'description': description,
      if (metadataJson != null) 'metadata_json': metadataJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AuditEventsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? timestamp,
    Value<String>? eventType,
    Value<String>? severity,
    Value<String>? description,
    Value<String?>? metadataJson,
    Value<int>? rowid,
  }) {
    return AuditEventsCompanion(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      eventType: eventType ?? this.eventType,
      severity: severity ?? this.severity,
      description: description ?? this.description,
      metadataJson: metadataJson ?? this.metadataJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (severity.present) {
      map['severity'] = Variable<String>(severity.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (metadataJson.present) {
      map['metadata_json'] = Variable<String>(metadataJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuditEventsCompanion(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('eventType: $eventType, ')
          ..write('severity: $severity, ')
          ..write('description: $description, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TrustedNodesTable trustedNodes = $TrustedNodesTable(this);
  late final $EvidenceLogsTable evidenceLogs = $EvidenceLogsTable(this);
  late final $AuditEventsTable auditEvents = $AuditEventsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    trustedNodes,
    evidenceLogs,
    auditEvents,
  ];
}

typedef $$TrustedNodesTableCreateCompanionBuilder =
    TrustedNodesCompanion Function({
      required String id,
      required String deviceId,
      required String nodeName,
      Value<String?> ipAddress,
      Value<String> role,
      required DateTime lastSeenAt,
      Value<bool> isAuthorized,
      Value<int> rowid,
    });
typedef $$TrustedNodesTableUpdateCompanionBuilder =
    TrustedNodesCompanion Function({
      Value<String> id,
      Value<String> deviceId,
      Value<String> nodeName,
      Value<String?> ipAddress,
      Value<String> role,
      Value<DateTime> lastSeenAt,
      Value<bool> isAuthorized,
      Value<int> rowid,
    });

class $$TrustedNodesTableFilterComposer
    extends Composer<_$AppDatabase, $TrustedNodesTable> {
  $$TrustedNodesTableFilterComposer({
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

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nodeName => $composableBuilder(
    column: $table.nodeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ipAddress => $composableBuilder(
    column: $table.ipAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAuthorized => $composableBuilder(
    column: $table.isAuthorized,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrustedNodesTableOrderingComposer
    extends Composer<_$AppDatabase, $TrustedNodesTable> {
  $$TrustedNodesTableOrderingComposer({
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

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nodeName => $composableBuilder(
    column: $table.nodeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ipAddress => $composableBuilder(
    column: $table.ipAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAuthorized => $composableBuilder(
    column: $table.isAuthorized,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrustedNodesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrustedNodesTable> {
  $$TrustedNodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get nodeName =>
      $composableBuilder(column: $table.nodeName, builder: (column) => column);

  GeneratedColumn<String> get ipAddress =>
      $composableBuilder(column: $table.ipAddress, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAuthorized => $composableBuilder(
    column: $table.isAuthorized,
    builder: (column) => column,
  );
}

class $$TrustedNodesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrustedNodesTable,
          TrustedNodeData,
          $$TrustedNodesTableFilterComposer,
          $$TrustedNodesTableOrderingComposer,
          $$TrustedNodesTableAnnotationComposer,
          $$TrustedNodesTableCreateCompanionBuilder,
          $$TrustedNodesTableUpdateCompanionBuilder,
          (
            TrustedNodeData,
            BaseReferences<_$AppDatabase, $TrustedNodesTable, TrustedNodeData>,
          ),
          TrustedNodeData,
          PrefetchHooks Function()
        > {
  $$TrustedNodesTableTableManager(_$AppDatabase db, $TrustedNodesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrustedNodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrustedNodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrustedNodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> nodeName = const Value.absent(),
                Value<String?> ipAddress = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<DateTime> lastSeenAt = const Value.absent(),
                Value<bool> isAuthorized = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrustedNodesCompanion(
                id: id,
                deviceId: deviceId,
                nodeName: nodeName,
                ipAddress: ipAddress,
                role: role,
                lastSeenAt: lastSeenAt,
                isAuthorized: isAuthorized,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String deviceId,
                required String nodeName,
                Value<String?> ipAddress = const Value.absent(),
                Value<String> role = const Value.absent(),
                required DateTime lastSeenAt,
                Value<bool> isAuthorized = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrustedNodesCompanion.insert(
                id: id,
                deviceId: deviceId,
                nodeName: nodeName,
                ipAddress: ipAddress,
                role: role,
                lastSeenAt: lastSeenAt,
                isAuthorized: isAuthorized,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrustedNodesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrustedNodesTable,
      TrustedNodeData,
      $$TrustedNodesTableFilterComposer,
      $$TrustedNodesTableOrderingComposer,
      $$TrustedNodesTableAnnotationComposer,
      $$TrustedNodesTableCreateCompanionBuilder,
      $$TrustedNodesTableUpdateCompanionBuilder,
      (
        TrustedNodeData,
        BaseReferences<_$AppDatabase, $TrustedNodesTable, TrustedNodeData>,
      ),
      TrustedNodeData,
      PrefetchHooks Function()
    >;
typedef $$EvidenceLogsTableCreateCompanionBuilder =
    EvidenceLogsCompanion Function({
      required String id,
      required String nodeId,
      required DateTime timestamp,
      required String filePath,
      Value<int> fileSize,
      required String mediaType,
      Value<String?> sha256Hash,
      Value<bool> isSynced,
      Value<int> rowid,
    });
typedef $$EvidenceLogsTableUpdateCompanionBuilder =
    EvidenceLogsCompanion Function({
      Value<String> id,
      Value<String> nodeId,
      Value<DateTime> timestamp,
      Value<String> filePath,
      Value<int> fileSize,
      Value<String> mediaType,
      Value<String?> sha256Hash,
      Value<bool> isSynced,
      Value<int> rowid,
    });

class $$EvidenceLogsTableFilterComposer
    extends Composer<_$AppDatabase, $EvidenceLogsTable> {
  $$EvidenceLogsTableFilterComposer({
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

  ColumnFilters<String> get nodeId => $composableBuilder(
    column: $table.nodeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256Hash => $composableBuilder(
    column: $table.sha256Hash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EvidenceLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $EvidenceLogsTable> {
  $$EvidenceLogsTableOrderingComposer({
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

  ColumnOrderings<String> get nodeId => $composableBuilder(
    column: $table.nodeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256Hash => $composableBuilder(
    column: $table.sha256Hash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EvidenceLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EvidenceLogsTable> {
  $$EvidenceLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nodeId =>
      $composableBuilder(column: $table.nodeId, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<String> get mediaType =>
      $composableBuilder(column: $table.mediaType, builder: (column) => column);

  GeneratedColumn<String> get sha256Hash => $composableBuilder(
    column: $table.sha256Hash,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);
}

class $$EvidenceLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EvidenceLogsTable,
          EvidenceLogData,
          $$EvidenceLogsTableFilterComposer,
          $$EvidenceLogsTableOrderingComposer,
          $$EvidenceLogsTableAnnotationComposer,
          $$EvidenceLogsTableCreateCompanionBuilder,
          $$EvidenceLogsTableUpdateCompanionBuilder,
          (
            EvidenceLogData,
            BaseReferences<_$AppDatabase, $EvidenceLogsTable, EvidenceLogData>,
          ),
          EvidenceLogData,
          PrefetchHooks Function()
        > {
  $$EvidenceLogsTableTableManager(_$AppDatabase db, $EvidenceLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EvidenceLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EvidenceLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EvidenceLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nodeId = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<int> fileSize = const Value.absent(),
                Value<String> mediaType = const Value.absent(),
                Value<String?> sha256Hash = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EvidenceLogsCompanion(
                id: id,
                nodeId: nodeId,
                timestamp: timestamp,
                filePath: filePath,
                fileSize: fileSize,
                mediaType: mediaType,
                sha256Hash: sha256Hash,
                isSynced: isSynced,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nodeId,
                required DateTime timestamp,
                required String filePath,
                Value<int> fileSize = const Value.absent(),
                required String mediaType,
                Value<String?> sha256Hash = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EvidenceLogsCompanion.insert(
                id: id,
                nodeId: nodeId,
                timestamp: timestamp,
                filePath: filePath,
                fileSize: fileSize,
                mediaType: mediaType,
                sha256Hash: sha256Hash,
                isSynced: isSynced,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EvidenceLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EvidenceLogsTable,
      EvidenceLogData,
      $$EvidenceLogsTableFilterComposer,
      $$EvidenceLogsTableOrderingComposer,
      $$EvidenceLogsTableAnnotationComposer,
      $$EvidenceLogsTableCreateCompanionBuilder,
      $$EvidenceLogsTableUpdateCompanionBuilder,
      (
        EvidenceLogData,
        BaseReferences<_$AppDatabase, $EvidenceLogsTable, EvidenceLogData>,
      ),
      EvidenceLogData,
      PrefetchHooks Function()
    >;
typedef $$AuditEventsTableCreateCompanionBuilder =
    AuditEventsCompanion Function({
      required String id,
      required DateTime timestamp,
      required String eventType,
      Value<String> severity,
      required String description,
      Value<String?> metadataJson,
      Value<int> rowid,
    });
typedef $$AuditEventsTableUpdateCompanionBuilder =
    AuditEventsCompanion Function({
      Value<String> id,
      Value<DateTime> timestamp,
      Value<String> eventType,
      Value<String> severity,
      Value<String> description,
      Value<String?> metadataJson,
      Value<int> rowid,
    });

class $$AuditEventsTableFilterComposer
    extends Composer<_$AppDatabase, $AuditEventsTable> {
  $$AuditEventsTableFilterComposer({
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

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AuditEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $AuditEventsTable> {
  $$AuditEventsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AuditEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AuditEventsTable> {
  $$AuditEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => column,
  );
}

class $$AuditEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AuditEventsTable,
          AuditEventData,
          $$AuditEventsTableFilterComposer,
          $$AuditEventsTableOrderingComposer,
          $$AuditEventsTableAnnotationComposer,
          $$AuditEventsTableCreateCompanionBuilder,
          $$AuditEventsTableUpdateCompanionBuilder,
          (
            AuditEventData,
            BaseReferences<_$AppDatabase, $AuditEventsTable, AuditEventData>,
          ),
          AuditEventData,
          PrefetchHooks Function()
        > {
  $$AuditEventsTableTableManager(_$AppDatabase db, $AuditEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuditEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuditEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuditEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String> severity = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> metadataJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuditEventsCompanion(
                id: id,
                timestamp: timestamp,
                eventType: eventType,
                severity: severity,
                description: description,
                metadataJson: metadataJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime timestamp,
                required String eventType,
                Value<String> severity = const Value.absent(),
                required String description,
                Value<String?> metadataJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuditEventsCompanion.insert(
                id: id,
                timestamp: timestamp,
                eventType: eventType,
                severity: severity,
                description: description,
                metadataJson: metadataJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AuditEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AuditEventsTable,
      AuditEventData,
      $$AuditEventsTableFilterComposer,
      $$AuditEventsTableOrderingComposer,
      $$AuditEventsTableAnnotationComposer,
      $$AuditEventsTableCreateCompanionBuilder,
      $$AuditEventsTableUpdateCompanionBuilder,
      (
        AuditEventData,
        BaseReferences<_$AppDatabase, $AuditEventsTable, AuditEventData>,
      ),
      AuditEventData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TrustedNodesTableTableManager get trustedNodes =>
      $$TrustedNodesTableTableManager(_db, _db.trustedNodes);
  $$EvidenceLogsTableTableManager get evidenceLogs =>
      $$EvidenceLogsTableTableManager(_db, _db.evidenceLogs);
  $$AuditEventsTableTableManager get auditEvents =>
      $$AuditEventsTableTableManager(_db, _db.auditEvents);
}

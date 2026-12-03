// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $KelasTableTable extends KelasTable
    with TableInfo<$KelasTableTable, KelasRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KelasTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kodeMeta = const VerificationMeta('kode');
  @override
  late final GeneratedColumn<int> kode = GeneratedColumn<int>(
    'KODE',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kelasMeta = const VerificationMeta('kelas');
  @override
  late final GeneratedColumn<String> kelas = GeneratedColumn<String>(
    'KELAS',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kode, kelas];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'KELAS';
  @override
  VerificationContext validateIntegrity(
    Insertable<KelasRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('KODE')) {
      context.handle(
        _kodeMeta,
        kode.isAcceptableOrUnknown(data['KODE']!, _kodeMeta),
      );
    }
    if (data.containsKey('KELAS')) {
      context.handle(
        _kelasMeta,
        kelas.isAcceptableOrUnknown(data['KELAS']!, _kelasMeta),
      );
    } else if (isInserting) {
      context.missing(_kelasMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kode};
  @override
  KelasRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KelasRow(
      kode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}KODE'],
      )!,
      kelas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}KELAS'],
      )!,
    );
  }

  @override
  $KelasTableTable createAlias(String alias) {
    return $KelasTableTable(attachedDatabase, alias);
  }
}

class KelasRow extends DataClass implements Insertable<KelasRow> {
  final int kode;
  final String kelas;
  const KelasRow({required this.kode, required this.kelas});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['KODE'] = Variable<int>(kode);
    map['KELAS'] = Variable<String>(kelas);
    return map;
  }

  KelasTableCompanion toCompanion(bool nullToAbsent) {
    return KelasTableCompanion(kode: Value(kode), kelas: Value(kelas));
  }

  factory KelasRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KelasRow(
      kode: serializer.fromJson<int>(json['kode']),
      kelas: serializer.fromJson<String>(json['kelas']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kode': serializer.toJson<int>(kode),
      'kelas': serializer.toJson<String>(kelas),
    };
  }

  KelasRow copyWith({int? kode, String? kelas}) =>
      KelasRow(kode: kode ?? this.kode, kelas: kelas ?? this.kelas);
  KelasRow copyWithCompanion(KelasTableCompanion data) {
    return KelasRow(
      kode: data.kode.present ? data.kode.value : this.kode,
      kelas: data.kelas.present ? data.kelas.value : this.kelas,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KelasRow(')
          ..write('kode: $kode, ')
          ..write('kelas: $kelas')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kode, kelas);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KelasRow &&
          other.kode == this.kode &&
          other.kelas == this.kelas);
}

class KelasTableCompanion extends UpdateCompanion<KelasRow> {
  final Value<int> kode;
  final Value<String> kelas;
  const KelasTableCompanion({
    this.kode = const Value.absent(),
    this.kelas = const Value.absent(),
  });
  KelasTableCompanion.insert({
    this.kode = const Value.absent(),
    required String kelas,
  }) : kelas = Value(kelas);
  static Insertable<KelasRow> custom({
    Expression<int>? kode,
    Expression<String>? kelas,
  }) {
    return RawValuesInsertable({
      if (kode != null) 'KODE': kode,
      if (kelas != null) 'KELAS': kelas,
    });
  }

  KelasTableCompanion copyWith({Value<int>? kode, Value<String>? kelas}) {
    return KelasTableCompanion(
      kode: kode ?? this.kode,
      kelas: kelas ?? this.kelas,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kode.present) {
      map['KODE'] = Variable<int>(kode.value);
    }
    if (kelas.present) {
      map['KELAS'] = Variable<String>(kelas.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KelasTableCompanion(')
          ..write('kode: $kode, ')
          ..write('kelas: $kelas')
          ..write(')'))
        .toString();
  }
}

class $NasabahTableTable extends NasabahTable
    with TableInfo<$NasabahTableTable, NasabahRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NasabahTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nomorMeta = const VerificationMeta('nomor');
  @override
  late final GeneratedColumn<int> nomor = GeneratedColumn<int>(
    'NOMOR',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'NAMA',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kelasMeta = const VerificationMeta('kelas');
  @override
  late final GeneratedColumn<String> kelas = GeneratedColumn<String>(
    'KELAS',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _alamatMeta = const VerificationMeta('alamat');
  @override
  late final GeneratedColumn<String> alamat = GeneratedColumn<String>(
    'ALAMAT',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _saldoMeta = const VerificationMeta('saldo');
  @override
  late final GeneratedColumn<int> saldo = GeneratedColumn<int>(
    'SALDO',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [nomor, nama, kelas, alamat, saldo];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'NASABAH';
  @override
  VerificationContext validateIntegrity(
    Insertable<NasabahRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('NOMOR')) {
      context.handle(
        _nomorMeta,
        nomor.isAcceptableOrUnknown(data['NOMOR']!, _nomorMeta),
      );
    }
    if (data.containsKey('NAMA')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['NAMA']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('KELAS')) {
      context.handle(
        _kelasMeta,
        kelas.isAcceptableOrUnknown(data['KELAS']!, _kelasMeta),
      );
    }
    if (data.containsKey('ALAMAT')) {
      context.handle(
        _alamatMeta,
        alamat.isAcceptableOrUnknown(data['ALAMAT']!, _alamatMeta),
      );
    }
    if (data.containsKey('SALDO')) {
      context.handle(
        _saldoMeta,
        saldo.isAcceptableOrUnknown(data['SALDO']!, _saldoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {nomor};
  @override
  NasabahRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NasabahRow(
      nomor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}NOMOR'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}NAMA'],
      )!,
      kelas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}KELAS'],
      )!,
      alamat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ALAMAT'],
      )!,
      saldo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}SALDO'],
      )!,
    );
  }

  @override
  $NasabahTableTable createAlias(String alias) {
    return $NasabahTableTable(attachedDatabase, alias);
  }
}

class NasabahRow extends DataClass implements Insertable<NasabahRow> {
  final int nomor;
  final String nama;
  final String kelas;
  final String alamat;
  final int saldo;
  const NasabahRow({
    required this.nomor,
    required this.nama,
    required this.kelas,
    required this.alamat,
    required this.saldo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['NOMOR'] = Variable<int>(nomor);
    map['NAMA'] = Variable<String>(nama);
    map['KELAS'] = Variable<String>(kelas);
    map['ALAMAT'] = Variable<String>(alamat);
    map['SALDO'] = Variable<int>(saldo);
    return map;
  }

  NasabahTableCompanion toCompanion(bool nullToAbsent) {
    return NasabahTableCompanion(
      nomor: Value(nomor),
      nama: Value(nama),
      kelas: Value(kelas),
      alamat: Value(alamat),
      saldo: Value(saldo),
    );
  }

  factory NasabahRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NasabahRow(
      nomor: serializer.fromJson<int>(json['nomor']),
      nama: serializer.fromJson<String>(json['nama']),
      kelas: serializer.fromJson<String>(json['kelas']),
      alamat: serializer.fromJson<String>(json['alamat']),
      saldo: serializer.fromJson<int>(json['saldo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'nomor': serializer.toJson<int>(nomor),
      'nama': serializer.toJson<String>(nama),
      'kelas': serializer.toJson<String>(kelas),
      'alamat': serializer.toJson<String>(alamat),
      'saldo': serializer.toJson<int>(saldo),
    };
  }

  NasabahRow copyWith({
    int? nomor,
    String? nama,
    String? kelas,
    String? alamat,
    int? saldo,
  }) => NasabahRow(
    nomor: nomor ?? this.nomor,
    nama: nama ?? this.nama,
    kelas: kelas ?? this.kelas,
    alamat: alamat ?? this.alamat,
    saldo: saldo ?? this.saldo,
  );
  NasabahRow copyWithCompanion(NasabahTableCompanion data) {
    return NasabahRow(
      nomor: data.nomor.present ? data.nomor.value : this.nomor,
      nama: data.nama.present ? data.nama.value : this.nama,
      kelas: data.kelas.present ? data.kelas.value : this.kelas,
      alamat: data.alamat.present ? data.alamat.value : this.alamat,
      saldo: data.saldo.present ? data.saldo.value : this.saldo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NasabahRow(')
          ..write('nomor: $nomor, ')
          ..write('nama: $nama, ')
          ..write('kelas: $kelas, ')
          ..write('alamat: $alamat, ')
          ..write('saldo: $saldo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(nomor, nama, kelas, alamat, saldo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NasabahRow &&
          other.nomor == this.nomor &&
          other.nama == this.nama &&
          other.kelas == this.kelas &&
          other.alamat == this.alamat &&
          other.saldo == this.saldo);
}

class NasabahTableCompanion extends UpdateCompanion<NasabahRow> {
  final Value<int> nomor;
  final Value<String> nama;
  final Value<String> kelas;
  final Value<String> alamat;
  final Value<int> saldo;
  const NasabahTableCompanion({
    this.nomor = const Value.absent(),
    this.nama = const Value.absent(),
    this.kelas = const Value.absent(),
    this.alamat = const Value.absent(),
    this.saldo = const Value.absent(),
  });
  NasabahTableCompanion.insert({
    this.nomor = const Value.absent(),
    required String nama,
    this.kelas = const Value.absent(),
    this.alamat = const Value.absent(),
    this.saldo = const Value.absent(),
  }) : nama = Value(nama);
  static Insertable<NasabahRow> custom({
    Expression<int>? nomor,
    Expression<String>? nama,
    Expression<String>? kelas,
    Expression<String>? alamat,
    Expression<int>? saldo,
  }) {
    return RawValuesInsertable({
      if (nomor != null) 'NOMOR': nomor,
      if (nama != null) 'NAMA': nama,
      if (kelas != null) 'KELAS': kelas,
      if (alamat != null) 'ALAMAT': alamat,
      if (saldo != null) 'SALDO': saldo,
    });
  }

  NasabahTableCompanion copyWith({
    Value<int>? nomor,
    Value<String>? nama,
    Value<String>? kelas,
    Value<String>? alamat,
    Value<int>? saldo,
  }) {
    return NasabahTableCompanion(
      nomor: nomor ?? this.nomor,
      nama: nama ?? this.nama,
      kelas: kelas ?? this.kelas,
      alamat: alamat ?? this.alamat,
      saldo: saldo ?? this.saldo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (nomor.present) {
      map['NOMOR'] = Variable<int>(nomor.value);
    }
    if (nama.present) {
      map['NAMA'] = Variable<String>(nama.value);
    }
    if (kelas.present) {
      map['KELAS'] = Variable<String>(kelas.value);
    }
    if (alamat.present) {
      map['ALAMAT'] = Variable<String>(alamat.value);
    }
    if (saldo.present) {
      map['SALDO'] = Variable<int>(saldo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NasabahTableCompanion(')
          ..write('nomor: $nomor, ')
          ..write('nama: $nama, ')
          ..write('kelas: $kelas, ')
          ..write('alamat: $alamat, ')
          ..write('saldo: $saldo')
          ..write(')'))
        .toString();
  }
}

class $TransaksiTableTable extends TransaksiTable
    with TableInfo<$TransaksiTableTable, TransaksiRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransaksiTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'ID',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<String> tanggal = GeneratedColumn<String>(
    'TANGGAL',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomorMeta = const VerificationMeta('nomor');
  @override
  late final GeneratedColumn<int> nomor = GeneratedColumn<int>(
    'NOMOR',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kelasMeta = const VerificationMeta('kelas');
  @override
  late final GeneratedColumn<String> kelas = GeneratedColumn<String>(
    'KELAS',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urutMeta = const VerificationMeta('urut');
  @override
  late final GeneratedColumn<String> urut = GeneratedColumn<String>(
    'URUT',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _trxMeta = const VerificationMeta('trx');
  @override
  late final GeneratedColumn<String> trx = GeneratedColumn<String>(
    'TRX',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setorMeta = const VerificationMeta('setor');
  @override
  late final GeneratedColumn<int> setor = GeneratedColumn<int>(
    'SETOR',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ambilMeta = const VerificationMeta('ambil');
  @override
  late final GeneratedColumn<int> ambil = GeneratedColumn<int>(
    'AMBIL',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _saldoMeta = const VerificationMeta('saldo');
  @override
  late final GeneratedColumn<int> saldo = GeneratedColumn<int>(
    'SALDO',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tellerMeta = const VerificationMeta('teller');
  @override
  late final GeneratedColumn<String> teller = GeneratedColumn<String>(
    'TELLER',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tanggal,
    nomor,
    kelas,
    urut,
    trx,
    setor,
    ambil,
    saldo,
    teller,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'TRANSAKSI';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransaksiRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ID')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['ID']!, _idMeta));
    }
    if (data.containsKey('TANGGAL')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['TANGGAL']!, _tanggalMeta),
      );
    } else if (isInserting) {
      context.missing(_tanggalMeta);
    }
    if (data.containsKey('NOMOR')) {
      context.handle(
        _nomorMeta,
        nomor.isAcceptableOrUnknown(data['NOMOR']!, _nomorMeta),
      );
    } else if (isInserting) {
      context.missing(_nomorMeta);
    }
    if (data.containsKey('KELAS')) {
      context.handle(
        _kelasMeta,
        kelas.isAcceptableOrUnknown(data['KELAS']!, _kelasMeta),
      );
    } else if (isInserting) {
      context.missing(_kelasMeta);
    }
    if (data.containsKey('URUT')) {
      context.handle(
        _urutMeta,
        urut.isAcceptableOrUnknown(data['URUT']!, _urutMeta),
      );
    } else if (isInserting) {
      context.missing(_urutMeta);
    }
    if (data.containsKey('TRX')) {
      context.handle(
        _trxMeta,
        trx.isAcceptableOrUnknown(data['TRX']!, _trxMeta),
      );
    } else if (isInserting) {
      context.missing(_trxMeta);
    }
    if (data.containsKey('SETOR')) {
      context.handle(
        _setorMeta,
        setor.isAcceptableOrUnknown(data['SETOR']!, _setorMeta),
      );
    }
    if (data.containsKey('AMBIL')) {
      context.handle(
        _ambilMeta,
        ambil.isAcceptableOrUnknown(data['AMBIL']!, _ambilMeta),
      );
    }
    if (data.containsKey('SALDO')) {
      context.handle(
        _saldoMeta,
        saldo.isAcceptableOrUnknown(data['SALDO']!, _saldoMeta),
      );
    } else if (isInserting) {
      context.missing(_saldoMeta);
    }
    if (data.containsKey('TELLER')) {
      context.handle(
        _tellerMeta,
        teller.isAcceptableOrUnknown(data['TELLER']!, _tellerMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransaksiRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransaksiRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ID'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}TANGGAL'],
      )!,
      nomor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}NOMOR'],
      )!,
      kelas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}KELAS'],
      )!,
      urut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}URUT'],
      )!,
      trx: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}TRX'],
      )!,
      setor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}SETOR'],
      )!,
      ambil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}AMBIL'],
      )!,
      saldo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}SALDO'],
      )!,
      teller: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}TELLER'],
      )!,
    );
  }

  @override
  $TransaksiTableTable createAlias(String alias) {
    return $TransaksiTableTable(attachedDatabase, alias);
  }
}

class TransaksiRow extends DataClass implements Insertable<TransaksiRow> {
  final int id;
  final String tanggal;
  final int nomor;
  final String kelas;
  final String urut;
  final String trx;
  final int setor;
  final int ambil;
  final int saldo;
  final String teller;
  const TransaksiRow({
    required this.id,
    required this.tanggal,
    required this.nomor,
    required this.kelas,
    required this.urut,
    required this.trx,
    required this.setor,
    required this.ambil,
    required this.saldo,
    required this.teller,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ID'] = Variable<int>(id);
    map['TANGGAL'] = Variable<String>(tanggal);
    map['NOMOR'] = Variable<int>(nomor);
    map['KELAS'] = Variable<String>(kelas);
    map['URUT'] = Variable<String>(urut);
    map['TRX'] = Variable<String>(trx);
    map['SETOR'] = Variable<int>(setor);
    map['AMBIL'] = Variable<int>(ambil);
    map['SALDO'] = Variable<int>(saldo);
    map['TELLER'] = Variable<String>(teller);
    return map;
  }

  TransaksiTableCompanion toCompanion(bool nullToAbsent) {
    return TransaksiTableCompanion(
      id: Value(id),
      tanggal: Value(tanggal),
      nomor: Value(nomor),
      kelas: Value(kelas),
      urut: Value(urut),
      trx: Value(trx),
      setor: Value(setor),
      ambil: Value(ambil),
      saldo: Value(saldo),
      teller: Value(teller),
    );
  }

  factory TransaksiRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransaksiRow(
      id: serializer.fromJson<int>(json['id']),
      tanggal: serializer.fromJson<String>(json['tanggal']),
      nomor: serializer.fromJson<int>(json['nomor']),
      kelas: serializer.fromJson<String>(json['kelas']),
      urut: serializer.fromJson<String>(json['urut']),
      trx: serializer.fromJson<String>(json['trx']),
      setor: serializer.fromJson<int>(json['setor']),
      ambil: serializer.fromJson<int>(json['ambil']),
      saldo: serializer.fromJson<int>(json['saldo']),
      teller: serializer.fromJson<String>(json['teller']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tanggal': serializer.toJson<String>(tanggal),
      'nomor': serializer.toJson<int>(nomor),
      'kelas': serializer.toJson<String>(kelas),
      'urut': serializer.toJson<String>(urut),
      'trx': serializer.toJson<String>(trx),
      'setor': serializer.toJson<int>(setor),
      'ambil': serializer.toJson<int>(ambil),
      'saldo': serializer.toJson<int>(saldo),
      'teller': serializer.toJson<String>(teller),
    };
  }

  TransaksiRow copyWith({
    int? id,
    String? tanggal,
    int? nomor,
    String? kelas,
    String? urut,
    String? trx,
    int? setor,
    int? ambil,
    int? saldo,
    String? teller,
  }) => TransaksiRow(
    id: id ?? this.id,
    tanggal: tanggal ?? this.tanggal,
    nomor: nomor ?? this.nomor,
    kelas: kelas ?? this.kelas,
    urut: urut ?? this.urut,
    trx: trx ?? this.trx,
    setor: setor ?? this.setor,
    ambil: ambil ?? this.ambil,
    saldo: saldo ?? this.saldo,
    teller: teller ?? this.teller,
  );
  TransaksiRow copyWithCompanion(TransaksiTableCompanion data) {
    return TransaksiRow(
      id: data.id.present ? data.id.value : this.id,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      nomor: data.nomor.present ? data.nomor.value : this.nomor,
      kelas: data.kelas.present ? data.kelas.value : this.kelas,
      urut: data.urut.present ? data.urut.value : this.urut,
      trx: data.trx.present ? data.trx.value : this.trx,
      setor: data.setor.present ? data.setor.value : this.setor,
      ambil: data.ambil.present ? data.ambil.value : this.ambil,
      saldo: data.saldo.present ? data.saldo.value : this.saldo,
      teller: data.teller.present ? data.teller.value : this.teller,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransaksiRow(')
          ..write('id: $id, ')
          ..write('tanggal: $tanggal, ')
          ..write('nomor: $nomor, ')
          ..write('kelas: $kelas, ')
          ..write('urut: $urut, ')
          ..write('trx: $trx, ')
          ..write('setor: $setor, ')
          ..write('ambil: $ambil, ')
          ..write('saldo: $saldo, ')
          ..write('teller: $teller')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tanggal,
    nomor,
    kelas,
    urut,
    trx,
    setor,
    ambil,
    saldo,
    teller,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransaksiRow &&
          other.id == this.id &&
          other.tanggal == this.tanggal &&
          other.nomor == this.nomor &&
          other.kelas == this.kelas &&
          other.urut == this.urut &&
          other.trx == this.trx &&
          other.setor == this.setor &&
          other.ambil == this.ambil &&
          other.saldo == this.saldo &&
          other.teller == this.teller);
}

class TransaksiTableCompanion extends UpdateCompanion<TransaksiRow> {
  final Value<int> id;
  final Value<String> tanggal;
  final Value<int> nomor;
  final Value<String> kelas;
  final Value<String> urut;
  final Value<String> trx;
  final Value<int> setor;
  final Value<int> ambil;
  final Value<int> saldo;
  final Value<String> teller;
  const TransaksiTableCompanion({
    this.id = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.nomor = const Value.absent(),
    this.kelas = const Value.absent(),
    this.urut = const Value.absent(),
    this.trx = const Value.absent(),
    this.setor = const Value.absent(),
    this.ambil = const Value.absent(),
    this.saldo = const Value.absent(),
    this.teller = const Value.absent(),
  });
  TransaksiTableCompanion.insert({
    this.id = const Value.absent(),
    required String tanggal,
    required int nomor,
    required String kelas,
    required String urut,
    required String trx,
    this.setor = const Value.absent(),
    this.ambil = const Value.absent(),
    required int saldo,
    this.teller = const Value.absent(),
  }) : tanggal = Value(tanggal),
       nomor = Value(nomor),
       kelas = Value(kelas),
       urut = Value(urut),
       trx = Value(trx),
       saldo = Value(saldo);
  static Insertable<TransaksiRow> custom({
    Expression<int>? id,
    Expression<String>? tanggal,
    Expression<int>? nomor,
    Expression<String>? kelas,
    Expression<String>? urut,
    Expression<String>? trx,
    Expression<int>? setor,
    Expression<int>? ambil,
    Expression<int>? saldo,
    Expression<String>? teller,
  }) {
    return RawValuesInsertable({
      if (id != null) 'ID': id,
      if (tanggal != null) 'TANGGAL': tanggal,
      if (nomor != null) 'NOMOR': nomor,
      if (kelas != null) 'KELAS': kelas,
      if (urut != null) 'URUT': urut,
      if (trx != null) 'TRX': trx,
      if (setor != null) 'SETOR': setor,
      if (ambil != null) 'AMBIL': ambil,
      if (saldo != null) 'SALDO': saldo,
      if (teller != null) 'TELLER': teller,
    });
  }

  TransaksiTableCompanion copyWith({
    Value<int>? id,
    Value<String>? tanggal,
    Value<int>? nomor,
    Value<String>? kelas,
    Value<String>? urut,
    Value<String>? trx,
    Value<int>? setor,
    Value<int>? ambil,
    Value<int>? saldo,
    Value<String>? teller,
  }) {
    return TransaksiTableCompanion(
      id: id ?? this.id,
      tanggal: tanggal ?? this.tanggal,
      nomor: nomor ?? this.nomor,
      kelas: kelas ?? this.kelas,
      urut: urut ?? this.urut,
      trx: trx ?? this.trx,
      setor: setor ?? this.setor,
      ambil: ambil ?? this.ambil,
      saldo: saldo ?? this.saldo,
      teller: teller ?? this.teller,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['ID'] = Variable<int>(id.value);
    }
    if (tanggal.present) {
      map['TANGGAL'] = Variable<String>(tanggal.value);
    }
    if (nomor.present) {
      map['NOMOR'] = Variable<int>(nomor.value);
    }
    if (kelas.present) {
      map['KELAS'] = Variable<String>(kelas.value);
    }
    if (urut.present) {
      map['URUT'] = Variable<String>(urut.value);
    }
    if (trx.present) {
      map['TRX'] = Variable<String>(trx.value);
    }
    if (setor.present) {
      map['SETOR'] = Variable<int>(setor.value);
    }
    if (ambil.present) {
      map['AMBIL'] = Variable<int>(ambil.value);
    }
    if (saldo.present) {
      map['SALDO'] = Variable<int>(saldo.value);
    }
    if (teller.present) {
      map['TELLER'] = Variable<String>(teller.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransaksiTableCompanion(')
          ..write('id: $id, ')
          ..write('tanggal: $tanggal, ')
          ..write('nomor: $nomor, ')
          ..write('kelas: $kelas, ')
          ..write('urut: $urut, ')
          ..write('trx: $trx, ')
          ..write('setor: $setor, ')
          ..write('ambil: $ambil, ')
          ..write('saldo: $saldo, ')
          ..write('teller: $teller')
          ..write(')'))
        .toString();
  }
}

class $BankTableTable extends BankTable
    with TableInfo<$BankTableTable, BankRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BankTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noMeta = const VerificationMeta('no');
  @override
  late final GeneratedColumn<int> no = GeneratedColumn<int>(
    'NO',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<String> tanggal = GeneratedColumn<String>(
    'TANGGAL',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kodeMeta = const VerificationMeta('kode');
  @override
  late final GeneratedColumn<String> kode = GeneratedColumn<String>(
    'KODE',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setorMeta = const VerificationMeta('setor');
  @override
  late final GeneratedColumn<int> setor = GeneratedColumn<int>(
    'SETOR',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ambilMeta = const VerificationMeta('ambil');
  @override
  late final GeneratedColumn<int> ambil = GeneratedColumn<int>(
    'AMBIL',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _saldoMeta = const VerificationMeta('saldo');
  @override
  late final GeneratedColumn<int> saldo = GeneratedColumn<int>(
    'SALDO',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    no,
    tanggal,
    kode,
    setor,
    ambil,
    saldo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'BANK';
  @override
  VerificationContext validateIntegrity(
    Insertable<BankRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('NO')) {
      context.handle(_noMeta, no.isAcceptableOrUnknown(data['NO']!, _noMeta));
    }
    if (data.containsKey('TANGGAL')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['TANGGAL']!, _tanggalMeta),
      );
    } else if (isInserting) {
      context.missing(_tanggalMeta);
    }
    if (data.containsKey('KODE')) {
      context.handle(
        _kodeMeta,
        kode.isAcceptableOrUnknown(data['KODE']!, _kodeMeta),
      );
    } else if (isInserting) {
      context.missing(_kodeMeta);
    }
    if (data.containsKey('SETOR')) {
      context.handle(
        _setorMeta,
        setor.isAcceptableOrUnknown(data['SETOR']!, _setorMeta),
      );
    }
    if (data.containsKey('AMBIL')) {
      context.handle(
        _ambilMeta,
        ambil.isAcceptableOrUnknown(data['AMBIL']!, _ambilMeta),
      );
    }
    if (data.containsKey('SALDO')) {
      context.handle(
        _saldoMeta,
        saldo.isAcceptableOrUnknown(data['SALDO']!, _saldoMeta),
      );
    } else if (isInserting) {
      context.missing(_saldoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {no};
  @override
  BankRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BankRow(
      no: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}NO'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}TANGGAL'],
      )!,
      kode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}KODE'],
      )!,
      setor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}SETOR'],
      )!,
      ambil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}AMBIL'],
      )!,
      saldo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}SALDO'],
      )!,
    );
  }

  @override
  $BankTableTable createAlias(String alias) {
    return $BankTableTable(attachedDatabase, alias);
  }
}

class BankRow extends DataClass implements Insertable<BankRow> {
  final int no;
  final String tanggal;
  final String kode;
  final int setor;
  final int ambil;
  final int saldo;
  const BankRow({
    required this.no,
    required this.tanggal,
    required this.kode,
    required this.setor,
    required this.ambil,
    required this.saldo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['NO'] = Variable<int>(no);
    map['TANGGAL'] = Variable<String>(tanggal);
    map['KODE'] = Variable<String>(kode);
    map['SETOR'] = Variable<int>(setor);
    map['AMBIL'] = Variable<int>(ambil);
    map['SALDO'] = Variable<int>(saldo);
    return map;
  }

  BankTableCompanion toCompanion(bool nullToAbsent) {
    return BankTableCompanion(
      no: Value(no),
      tanggal: Value(tanggal),
      kode: Value(kode),
      setor: Value(setor),
      ambil: Value(ambil),
      saldo: Value(saldo),
    );
  }

  factory BankRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BankRow(
      no: serializer.fromJson<int>(json['no']),
      tanggal: serializer.fromJson<String>(json['tanggal']),
      kode: serializer.fromJson<String>(json['kode']),
      setor: serializer.fromJson<int>(json['setor']),
      ambil: serializer.fromJson<int>(json['ambil']),
      saldo: serializer.fromJson<int>(json['saldo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'no': serializer.toJson<int>(no),
      'tanggal': serializer.toJson<String>(tanggal),
      'kode': serializer.toJson<String>(kode),
      'setor': serializer.toJson<int>(setor),
      'ambil': serializer.toJson<int>(ambil),
      'saldo': serializer.toJson<int>(saldo),
    };
  }

  BankRow copyWith({
    int? no,
    String? tanggal,
    String? kode,
    int? setor,
    int? ambil,
    int? saldo,
  }) => BankRow(
    no: no ?? this.no,
    tanggal: tanggal ?? this.tanggal,
    kode: kode ?? this.kode,
    setor: setor ?? this.setor,
    ambil: ambil ?? this.ambil,
    saldo: saldo ?? this.saldo,
  );
  BankRow copyWithCompanion(BankTableCompanion data) {
    return BankRow(
      no: data.no.present ? data.no.value : this.no,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      kode: data.kode.present ? data.kode.value : this.kode,
      setor: data.setor.present ? data.setor.value : this.setor,
      ambil: data.ambil.present ? data.ambil.value : this.ambil,
      saldo: data.saldo.present ? data.saldo.value : this.saldo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BankRow(')
          ..write('no: $no, ')
          ..write('tanggal: $tanggal, ')
          ..write('kode: $kode, ')
          ..write('setor: $setor, ')
          ..write('ambil: $ambil, ')
          ..write('saldo: $saldo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(no, tanggal, kode, setor, ambil, saldo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BankRow &&
          other.no == this.no &&
          other.tanggal == this.tanggal &&
          other.kode == this.kode &&
          other.setor == this.setor &&
          other.ambil == this.ambil &&
          other.saldo == this.saldo);
}

class BankTableCompanion extends UpdateCompanion<BankRow> {
  final Value<int> no;
  final Value<String> tanggal;
  final Value<String> kode;
  final Value<int> setor;
  final Value<int> ambil;
  final Value<int> saldo;
  const BankTableCompanion({
    this.no = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.kode = const Value.absent(),
    this.setor = const Value.absent(),
    this.ambil = const Value.absent(),
    this.saldo = const Value.absent(),
  });
  BankTableCompanion.insert({
    this.no = const Value.absent(),
    required String tanggal,
    required String kode,
    this.setor = const Value.absent(),
    this.ambil = const Value.absent(),
    required int saldo,
  }) : tanggal = Value(tanggal),
       kode = Value(kode),
       saldo = Value(saldo);
  static Insertable<BankRow> custom({
    Expression<int>? no,
    Expression<String>? tanggal,
    Expression<String>? kode,
    Expression<int>? setor,
    Expression<int>? ambil,
    Expression<int>? saldo,
  }) {
    return RawValuesInsertable({
      if (no != null) 'NO': no,
      if (tanggal != null) 'TANGGAL': tanggal,
      if (kode != null) 'KODE': kode,
      if (setor != null) 'SETOR': setor,
      if (ambil != null) 'AMBIL': ambil,
      if (saldo != null) 'SALDO': saldo,
    });
  }

  BankTableCompanion copyWith({
    Value<int>? no,
    Value<String>? tanggal,
    Value<String>? kode,
    Value<int>? setor,
    Value<int>? ambil,
    Value<int>? saldo,
  }) {
    return BankTableCompanion(
      no: no ?? this.no,
      tanggal: tanggal ?? this.tanggal,
      kode: kode ?? this.kode,
      setor: setor ?? this.setor,
      ambil: ambil ?? this.ambil,
      saldo: saldo ?? this.saldo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (no.present) {
      map['NO'] = Variable<int>(no.value);
    }
    if (tanggal.present) {
      map['TANGGAL'] = Variable<String>(tanggal.value);
    }
    if (kode.present) {
      map['KODE'] = Variable<String>(kode.value);
    }
    if (setor.present) {
      map['SETOR'] = Variable<int>(setor.value);
    }
    if (ambil.present) {
      map['AMBIL'] = Variable<int>(ambil.value);
    }
    if (saldo.present) {
      map['SALDO'] = Variable<int>(saldo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BankTableCompanion(')
          ..write('no: $no, ')
          ..write('tanggal: $tanggal, ')
          ..write('kode: $kode, ')
          ..write('setor: $setor, ')
          ..write('ambil: $ambil, ')
          ..write('saldo: $saldo')
          ..write(')'))
        .toString();
  }
}

class $PeminjamTableTable extends PeminjamTable
    with TableInfo<$PeminjamTableTable, PeminjamRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeminjamTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nomorMeta = const VerificationMeta('nomor');
  @override
  late final GeneratedColumn<int> nomor = GeneratedColumn<int>(
    'NOMOR',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'NAMA',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jabatanMeta = const VerificationMeta(
    'jabatan',
  );
  @override
  late final GeneratedColumn<String> jabatan = GeneratedColumn<String>(
    'JABATAN',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _alamatMeta = const VerificationMeta('alamat');
  @override
  late final GeneratedColumn<String> alamat = GeneratedColumn<String>(
    'ALAMAT',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _nohpMeta = const VerificationMeta('nohp');
  @override
  late final GeneratedColumn<String> nohp = GeneratedColumn<String>(
    'NOHP',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'TOTAL',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bayarMeta = const VerificationMeta('bayar');
  @override
  late final GeneratedColumn<int> bayar = GeneratedColumn<int>(
    'BAYAR',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sisaMeta = const VerificationMeta('sisa');
  @override
  late final GeneratedColumn<int> sisa = GeneratedColumn<int>(
    'SISA',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    nomor,
    nama,
    jabatan,
    alamat,
    nohp,
    total,
    bayar,
    sisa,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'PEMINJAM';
  @override
  VerificationContext validateIntegrity(
    Insertable<PeminjamRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('NOMOR')) {
      context.handle(
        _nomorMeta,
        nomor.isAcceptableOrUnknown(data['NOMOR']!, _nomorMeta),
      );
    }
    if (data.containsKey('NAMA')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['NAMA']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('JABATAN')) {
      context.handle(
        _jabatanMeta,
        jabatan.isAcceptableOrUnknown(data['JABATAN']!, _jabatanMeta),
      );
    }
    if (data.containsKey('ALAMAT')) {
      context.handle(
        _alamatMeta,
        alamat.isAcceptableOrUnknown(data['ALAMAT']!, _alamatMeta),
      );
    }
    if (data.containsKey('NOHP')) {
      context.handle(
        _nohpMeta,
        nohp.isAcceptableOrUnknown(data['NOHP']!, _nohpMeta),
      );
    }
    if (data.containsKey('TOTAL')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['TOTAL']!, _totalMeta),
      );
    }
    if (data.containsKey('BAYAR')) {
      context.handle(
        _bayarMeta,
        bayar.isAcceptableOrUnknown(data['BAYAR']!, _bayarMeta),
      );
    }
    if (data.containsKey('SISA')) {
      context.handle(
        _sisaMeta,
        sisa.isAcceptableOrUnknown(data['SISA']!, _sisaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {nomor};
  @override
  PeminjamRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PeminjamRow(
      nomor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}NOMOR'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}NAMA'],
      )!,
      jabatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}JABATAN'],
      )!,
      alamat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ALAMAT'],
      )!,
      nohp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}NOHP'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}TOTAL'],
      )!,
      bayar: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}BAYAR'],
      )!,
      sisa: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}SISA'],
      )!,
    );
  }

  @override
  $PeminjamTableTable createAlias(String alias) {
    return $PeminjamTableTable(attachedDatabase, alias);
  }
}

class PeminjamRow extends DataClass implements Insertable<PeminjamRow> {
  final int nomor;
  final String nama;
  final String jabatan;
  final String alamat;
  final String nohp;
  final int total;
  final int bayar;
  final int sisa;
  const PeminjamRow({
    required this.nomor,
    required this.nama,
    required this.jabatan,
    required this.alamat,
    required this.nohp,
    required this.total,
    required this.bayar,
    required this.sisa,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['NOMOR'] = Variable<int>(nomor);
    map['NAMA'] = Variable<String>(nama);
    map['JABATAN'] = Variable<String>(jabatan);
    map['ALAMAT'] = Variable<String>(alamat);
    map['NOHP'] = Variable<String>(nohp);
    map['TOTAL'] = Variable<int>(total);
    map['BAYAR'] = Variable<int>(bayar);
    map['SISA'] = Variable<int>(sisa);
    return map;
  }

  PeminjamTableCompanion toCompanion(bool nullToAbsent) {
    return PeminjamTableCompanion(
      nomor: Value(nomor),
      nama: Value(nama),
      jabatan: Value(jabatan),
      alamat: Value(alamat),
      nohp: Value(nohp),
      total: Value(total),
      bayar: Value(bayar),
      sisa: Value(sisa),
    );
  }

  factory PeminjamRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PeminjamRow(
      nomor: serializer.fromJson<int>(json['nomor']),
      nama: serializer.fromJson<String>(json['nama']),
      jabatan: serializer.fromJson<String>(json['jabatan']),
      alamat: serializer.fromJson<String>(json['alamat']),
      nohp: serializer.fromJson<String>(json['nohp']),
      total: serializer.fromJson<int>(json['total']),
      bayar: serializer.fromJson<int>(json['bayar']),
      sisa: serializer.fromJson<int>(json['sisa']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'nomor': serializer.toJson<int>(nomor),
      'nama': serializer.toJson<String>(nama),
      'jabatan': serializer.toJson<String>(jabatan),
      'alamat': serializer.toJson<String>(alamat),
      'nohp': serializer.toJson<String>(nohp),
      'total': serializer.toJson<int>(total),
      'bayar': serializer.toJson<int>(bayar),
      'sisa': serializer.toJson<int>(sisa),
    };
  }

  PeminjamRow copyWith({
    int? nomor,
    String? nama,
    String? jabatan,
    String? alamat,
    String? nohp,
    int? total,
    int? bayar,
    int? sisa,
  }) => PeminjamRow(
    nomor: nomor ?? this.nomor,
    nama: nama ?? this.nama,
    jabatan: jabatan ?? this.jabatan,
    alamat: alamat ?? this.alamat,
    nohp: nohp ?? this.nohp,
    total: total ?? this.total,
    bayar: bayar ?? this.bayar,
    sisa: sisa ?? this.sisa,
  );
  PeminjamRow copyWithCompanion(PeminjamTableCompanion data) {
    return PeminjamRow(
      nomor: data.nomor.present ? data.nomor.value : this.nomor,
      nama: data.nama.present ? data.nama.value : this.nama,
      jabatan: data.jabatan.present ? data.jabatan.value : this.jabatan,
      alamat: data.alamat.present ? data.alamat.value : this.alamat,
      nohp: data.nohp.present ? data.nohp.value : this.nohp,
      total: data.total.present ? data.total.value : this.total,
      bayar: data.bayar.present ? data.bayar.value : this.bayar,
      sisa: data.sisa.present ? data.sisa.value : this.sisa,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PeminjamRow(')
          ..write('nomor: $nomor, ')
          ..write('nama: $nama, ')
          ..write('jabatan: $jabatan, ')
          ..write('alamat: $alamat, ')
          ..write('nohp: $nohp, ')
          ..write('total: $total, ')
          ..write('bayar: $bayar, ')
          ..write('sisa: $sisa')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(nomor, nama, jabatan, alamat, nohp, total, bayar, sisa);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PeminjamRow &&
          other.nomor == this.nomor &&
          other.nama == this.nama &&
          other.jabatan == this.jabatan &&
          other.alamat == this.alamat &&
          other.nohp == this.nohp &&
          other.total == this.total &&
          other.bayar == this.bayar &&
          other.sisa == this.sisa);
}

class PeminjamTableCompanion extends UpdateCompanion<PeminjamRow> {
  final Value<int> nomor;
  final Value<String> nama;
  final Value<String> jabatan;
  final Value<String> alamat;
  final Value<String> nohp;
  final Value<int> total;
  final Value<int> bayar;
  final Value<int> sisa;
  const PeminjamTableCompanion({
    this.nomor = const Value.absent(),
    this.nama = const Value.absent(),
    this.jabatan = const Value.absent(),
    this.alamat = const Value.absent(),
    this.nohp = const Value.absent(),
    this.total = const Value.absent(),
    this.bayar = const Value.absent(),
    this.sisa = const Value.absent(),
  });
  PeminjamTableCompanion.insert({
    this.nomor = const Value.absent(),
    required String nama,
    this.jabatan = const Value.absent(),
    this.alamat = const Value.absent(),
    this.nohp = const Value.absent(),
    this.total = const Value.absent(),
    this.bayar = const Value.absent(),
    this.sisa = const Value.absent(),
  }) : nama = Value(nama);
  static Insertable<PeminjamRow> custom({
    Expression<int>? nomor,
    Expression<String>? nama,
    Expression<String>? jabatan,
    Expression<String>? alamat,
    Expression<String>? nohp,
    Expression<int>? total,
    Expression<int>? bayar,
    Expression<int>? sisa,
  }) {
    return RawValuesInsertable({
      if (nomor != null) 'NOMOR': nomor,
      if (nama != null) 'NAMA': nama,
      if (jabatan != null) 'JABATAN': jabatan,
      if (alamat != null) 'ALAMAT': alamat,
      if (nohp != null) 'NOHP': nohp,
      if (total != null) 'TOTAL': total,
      if (bayar != null) 'BAYAR': bayar,
      if (sisa != null) 'SISA': sisa,
    });
  }

  PeminjamTableCompanion copyWith({
    Value<int>? nomor,
    Value<String>? nama,
    Value<String>? jabatan,
    Value<String>? alamat,
    Value<String>? nohp,
    Value<int>? total,
    Value<int>? bayar,
    Value<int>? sisa,
  }) {
    return PeminjamTableCompanion(
      nomor: nomor ?? this.nomor,
      nama: nama ?? this.nama,
      jabatan: jabatan ?? this.jabatan,
      alamat: alamat ?? this.alamat,
      nohp: nohp ?? this.nohp,
      total: total ?? this.total,
      bayar: bayar ?? this.bayar,
      sisa: sisa ?? this.sisa,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (nomor.present) {
      map['NOMOR'] = Variable<int>(nomor.value);
    }
    if (nama.present) {
      map['NAMA'] = Variable<String>(nama.value);
    }
    if (jabatan.present) {
      map['JABATAN'] = Variable<String>(jabatan.value);
    }
    if (alamat.present) {
      map['ALAMAT'] = Variable<String>(alamat.value);
    }
    if (nohp.present) {
      map['NOHP'] = Variable<String>(nohp.value);
    }
    if (total.present) {
      map['TOTAL'] = Variable<int>(total.value);
    }
    if (bayar.present) {
      map['BAYAR'] = Variable<int>(bayar.value);
    }
    if (sisa.present) {
      map['SISA'] = Variable<int>(sisa.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeminjamTableCompanion(')
          ..write('nomor: $nomor, ')
          ..write('nama: $nama, ')
          ..write('jabatan: $jabatan, ')
          ..write('alamat: $alamat, ')
          ..write('nohp: $nohp, ')
          ..write('total: $total, ')
          ..write('bayar: $bayar, ')
          ..write('sisa: $sisa')
          ..write(')'))
        .toString();
  }
}

class $PinjamanTableTable extends PinjamanTable
    with TableInfo<$PinjamanTableTable, PinjamanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PinjamanTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noMeta = const VerificationMeta('no');
  @override
  late final GeneratedColumn<String> no = GeneratedColumn<String>(
    'NO',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<String> tanggal = GeneratedColumn<String>(
    'TANGGAL',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kodePeminjamMeta = const VerificationMeta(
    'kodePeminjam',
  );
  @override
  late final GeneratedColumn<int> kodePeminjam = GeneratedColumn<int>(
    'KODEPEMINJAM',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinjamanMeta = const VerificationMeta(
    'pinjaman',
  );
  @override
  late final GeneratedColumn<int> pinjaman = GeneratedColumn<int>(
    'PINJAMAN',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setoranMeta = const VerificationMeta(
    'setoran',
  );
  @override
  late final GeneratedColumn<int> setoran = GeneratedColumn<int>(
    'SETORAN',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sisaMeta = const VerificationMeta('sisa');
  @override
  late final GeneratedColumn<int> sisa = GeneratedColumn<int>(
    'SISA',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keteranganMeta = const VerificationMeta(
    'keterangan',
  );
  @override
  late final GeneratedColumn<String> keterangan = GeneratedColumn<String>(
    'KETERANGAN',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('BELUM LUNAS'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    no,
    tanggal,
    kodePeminjam,
    pinjaman,
    setoran,
    sisa,
    keterangan,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'PINJAMAN';
  @override
  VerificationContext validateIntegrity(
    Insertable<PinjamanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('NO')) {
      context.handle(_noMeta, no.isAcceptableOrUnknown(data['NO']!, _noMeta));
    } else if (isInserting) {
      context.missing(_noMeta);
    }
    if (data.containsKey('TANGGAL')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['TANGGAL']!, _tanggalMeta),
      );
    } else if (isInserting) {
      context.missing(_tanggalMeta);
    }
    if (data.containsKey('KODEPEMINJAM')) {
      context.handle(
        _kodePeminjamMeta,
        kodePeminjam.isAcceptableOrUnknown(
          data['KODEPEMINJAM']!,
          _kodePeminjamMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_kodePeminjamMeta);
    }
    if (data.containsKey('PINJAMAN')) {
      context.handle(
        _pinjamanMeta,
        pinjaman.isAcceptableOrUnknown(data['PINJAMAN']!, _pinjamanMeta),
      );
    } else if (isInserting) {
      context.missing(_pinjamanMeta);
    }
    if (data.containsKey('SETORAN')) {
      context.handle(
        _setoranMeta,
        setoran.isAcceptableOrUnknown(data['SETORAN']!, _setoranMeta),
      );
    }
    if (data.containsKey('SISA')) {
      context.handle(
        _sisaMeta,
        sisa.isAcceptableOrUnknown(data['SISA']!, _sisaMeta),
      );
    } else if (isInserting) {
      context.missing(_sisaMeta);
    }
    if (data.containsKey('KETERANGAN')) {
      context.handle(
        _keteranganMeta,
        keterangan.isAcceptableOrUnknown(data['KETERANGAN']!, _keteranganMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {no};
  @override
  PinjamanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PinjamanRow(
      no: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}NO'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}TANGGAL'],
      )!,
      kodePeminjam: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}KODEPEMINJAM'],
      )!,
      pinjaman: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}PINJAMAN'],
      )!,
      setoran: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}SETORAN'],
      )!,
      sisa: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}SISA'],
      )!,
      keterangan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}KETERANGAN'],
      )!,
    );
  }

  @override
  $PinjamanTableTable createAlias(String alias) {
    return $PinjamanTableTable(attachedDatabase, alias);
  }
}

class PinjamanRow extends DataClass implements Insertable<PinjamanRow> {
  final String no;
  final String tanggal;
  final int kodePeminjam;
  final int pinjaman;
  final int setoran;
  final int sisa;
  final String keterangan;
  const PinjamanRow({
    required this.no,
    required this.tanggal,
    required this.kodePeminjam,
    required this.pinjaman,
    required this.setoran,
    required this.sisa,
    required this.keterangan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['NO'] = Variable<String>(no);
    map['TANGGAL'] = Variable<String>(tanggal);
    map['KODEPEMINJAM'] = Variable<int>(kodePeminjam);
    map['PINJAMAN'] = Variable<int>(pinjaman);
    map['SETORAN'] = Variable<int>(setoran);
    map['SISA'] = Variable<int>(sisa);
    map['KETERANGAN'] = Variable<String>(keterangan);
    return map;
  }

  PinjamanTableCompanion toCompanion(bool nullToAbsent) {
    return PinjamanTableCompanion(
      no: Value(no),
      tanggal: Value(tanggal),
      kodePeminjam: Value(kodePeminjam),
      pinjaman: Value(pinjaman),
      setoran: Value(setoran),
      sisa: Value(sisa),
      keterangan: Value(keterangan),
    );
  }

  factory PinjamanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PinjamanRow(
      no: serializer.fromJson<String>(json['no']),
      tanggal: serializer.fromJson<String>(json['tanggal']),
      kodePeminjam: serializer.fromJson<int>(json['kodePeminjam']),
      pinjaman: serializer.fromJson<int>(json['pinjaman']),
      setoran: serializer.fromJson<int>(json['setoran']),
      sisa: serializer.fromJson<int>(json['sisa']),
      keterangan: serializer.fromJson<String>(json['keterangan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'no': serializer.toJson<String>(no),
      'tanggal': serializer.toJson<String>(tanggal),
      'kodePeminjam': serializer.toJson<int>(kodePeminjam),
      'pinjaman': serializer.toJson<int>(pinjaman),
      'setoran': serializer.toJson<int>(setoran),
      'sisa': serializer.toJson<int>(sisa),
      'keterangan': serializer.toJson<String>(keterangan),
    };
  }

  PinjamanRow copyWith({
    String? no,
    String? tanggal,
    int? kodePeminjam,
    int? pinjaman,
    int? setoran,
    int? sisa,
    String? keterangan,
  }) => PinjamanRow(
    no: no ?? this.no,
    tanggal: tanggal ?? this.tanggal,
    kodePeminjam: kodePeminjam ?? this.kodePeminjam,
    pinjaman: pinjaman ?? this.pinjaman,
    setoran: setoran ?? this.setoran,
    sisa: sisa ?? this.sisa,
    keterangan: keterangan ?? this.keterangan,
  );
  PinjamanRow copyWithCompanion(PinjamanTableCompanion data) {
    return PinjamanRow(
      no: data.no.present ? data.no.value : this.no,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      kodePeminjam: data.kodePeminjam.present
          ? data.kodePeminjam.value
          : this.kodePeminjam,
      pinjaman: data.pinjaman.present ? data.pinjaman.value : this.pinjaman,
      setoran: data.setoran.present ? data.setoran.value : this.setoran,
      sisa: data.sisa.present ? data.sisa.value : this.sisa,
      keterangan: data.keterangan.present
          ? data.keterangan.value
          : this.keterangan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PinjamanRow(')
          ..write('no: $no, ')
          ..write('tanggal: $tanggal, ')
          ..write('kodePeminjam: $kodePeminjam, ')
          ..write('pinjaman: $pinjaman, ')
          ..write('setoran: $setoran, ')
          ..write('sisa: $sisa, ')
          ..write('keterangan: $keterangan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    no,
    tanggal,
    kodePeminjam,
    pinjaman,
    setoran,
    sisa,
    keterangan,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PinjamanRow &&
          other.no == this.no &&
          other.tanggal == this.tanggal &&
          other.kodePeminjam == this.kodePeminjam &&
          other.pinjaman == this.pinjaman &&
          other.setoran == this.setoran &&
          other.sisa == this.sisa &&
          other.keterangan == this.keterangan);
}

class PinjamanTableCompanion extends UpdateCompanion<PinjamanRow> {
  final Value<String> no;
  final Value<String> tanggal;
  final Value<int> kodePeminjam;
  final Value<int> pinjaman;
  final Value<int> setoran;
  final Value<int> sisa;
  final Value<String> keterangan;
  final Value<int> rowid;
  const PinjamanTableCompanion({
    this.no = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.kodePeminjam = const Value.absent(),
    this.pinjaman = const Value.absent(),
    this.setoran = const Value.absent(),
    this.sisa = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PinjamanTableCompanion.insert({
    required String no,
    required String tanggal,
    required int kodePeminjam,
    required int pinjaman,
    this.setoran = const Value.absent(),
    required int sisa,
    this.keterangan = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : no = Value(no),
       tanggal = Value(tanggal),
       kodePeminjam = Value(kodePeminjam),
       pinjaman = Value(pinjaman),
       sisa = Value(sisa);
  static Insertable<PinjamanRow> custom({
    Expression<String>? no,
    Expression<String>? tanggal,
    Expression<int>? kodePeminjam,
    Expression<int>? pinjaman,
    Expression<int>? setoran,
    Expression<int>? sisa,
    Expression<String>? keterangan,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (no != null) 'NO': no,
      if (tanggal != null) 'TANGGAL': tanggal,
      if (kodePeminjam != null) 'KODEPEMINJAM': kodePeminjam,
      if (pinjaman != null) 'PINJAMAN': pinjaman,
      if (setoran != null) 'SETORAN': setoran,
      if (sisa != null) 'SISA': sisa,
      if (keterangan != null) 'KETERANGAN': keterangan,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PinjamanTableCompanion copyWith({
    Value<String>? no,
    Value<String>? tanggal,
    Value<int>? kodePeminjam,
    Value<int>? pinjaman,
    Value<int>? setoran,
    Value<int>? sisa,
    Value<String>? keterangan,
    Value<int>? rowid,
  }) {
    return PinjamanTableCompanion(
      no: no ?? this.no,
      tanggal: tanggal ?? this.tanggal,
      kodePeminjam: kodePeminjam ?? this.kodePeminjam,
      pinjaman: pinjaman ?? this.pinjaman,
      setoran: setoran ?? this.setoran,
      sisa: sisa ?? this.sisa,
      keterangan: keterangan ?? this.keterangan,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (no.present) {
      map['NO'] = Variable<String>(no.value);
    }
    if (tanggal.present) {
      map['TANGGAL'] = Variable<String>(tanggal.value);
    }
    if (kodePeminjam.present) {
      map['KODEPEMINJAM'] = Variable<int>(kodePeminjam.value);
    }
    if (pinjaman.present) {
      map['PINJAMAN'] = Variable<int>(pinjaman.value);
    }
    if (setoran.present) {
      map['SETORAN'] = Variable<int>(setoran.value);
    }
    if (sisa.present) {
      map['SISA'] = Variable<int>(sisa.value);
    }
    if (keterangan.present) {
      map['KETERANGAN'] = Variable<String>(keterangan.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PinjamanTableCompanion(')
          ..write('no: $no, ')
          ..write('tanggal: $tanggal, ')
          ..write('kodePeminjam: $kodePeminjam, ')
          ..write('pinjaman: $pinjaman, ')
          ..write('setoran: $setoran, ')
          ..write('sisa: $sisa, ')
          ..write('keterangan: $keterangan, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PembayaranTableTable extends PembayaranTable
    with TableInfo<$PembayaranTableTable, PembayaranRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PembayaranTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noMeta = const VerificationMeta('no');
  @override
  late final GeneratedColumn<String> no = GeneratedColumn<String>(
    'NO',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<String> tanggal = GeneratedColumn<String>(
    'TANGGAL',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noTransMeta = const VerificationMeta(
    'noTrans',
  );
  @override
  late final GeneratedColumn<String> noTrans = GeneratedColumn<String>(
    'NOTRANS',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kodeMeta = const VerificationMeta('kode');
  @override
  late final GeneratedColumn<int> kode = GeneratedColumn<int>(
    'KODE',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinjamanMeta = const VerificationMeta(
    'pinjaman',
  );
  @override
  late final GeneratedColumn<int> pinjaman = GeneratedColumn<int>(
    'PINJAMAN',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setoranMeta = const VerificationMeta(
    'setoran',
  );
  @override
  late final GeneratedColumn<int> setoran = GeneratedColumn<int>(
    'SETORAN',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sisaMeta = const VerificationMeta('sisa');
  @override
  late final GeneratedColumn<int> sisa = GeneratedColumn<int>(
    'SISA',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keteranganMeta = const VerificationMeta(
    'keterangan',
  );
  @override
  late final GeneratedColumn<String> keterangan = GeneratedColumn<String>(
    'KETERANGAN',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    no,
    tanggal,
    noTrans,
    kode,
    pinjaman,
    setoran,
    sisa,
    keterangan,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'PEMBAYARAN';
  @override
  VerificationContext validateIntegrity(
    Insertable<PembayaranRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('NO')) {
      context.handle(_noMeta, no.isAcceptableOrUnknown(data['NO']!, _noMeta));
    } else if (isInserting) {
      context.missing(_noMeta);
    }
    if (data.containsKey('TANGGAL')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['TANGGAL']!, _tanggalMeta),
      );
    } else if (isInserting) {
      context.missing(_tanggalMeta);
    }
    if (data.containsKey('NOTRANS')) {
      context.handle(
        _noTransMeta,
        noTrans.isAcceptableOrUnknown(data['NOTRANS']!, _noTransMeta),
      );
    } else if (isInserting) {
      context.missing(_noTransMeta);
    }
    if (data.containsKey('KODE')) {
      context.handle(
        _kodeMeta,
        kode.isAcceptableOrUnknown(data['KODE']!, _kodeMeta),
      );
    } else if (isInserting) {
      context.missing(_kodeMeta);
    }
    if (data.containsKey('PINJAMAN')) {
      context.handle(
        _pinjamanMeta,
        pinjaman.isAcceptableOrUnknown(data['PINJAMAN']!, _pinjamanMeta),
      );
    } else if (isInserting) {
      context.missing(_pinjamanMeta);
    }
    if (data.containsKey('SETORAN')) {
      context.handle(
        _setoranMeta,
        setoran.isAcceptableOrUnknown(data['SETORAN']!, _setoranMeta),
      );
    } else if (isInserting) {
      context.missing(_setoranMeta);
    }
    if (data.containsKey('SISA')) {
      context.handle(
        _sisaMeta,
        sisa.isAcceptableOrUnknown(data['SISA']!, _sisaMeta),
      );
    } else if (isInserting) {
      context.missing(_sisaMeta);
    }
    if (data.containsKey('KETERANGAN')) {
      context.handle(
        _keteranganMeta,
        keterangan.isAcceptableOrUnknown(data['KETERANGAN']!, _keteranganMeta),
      );
    } else if (isInserting) {
      context.missing(_keteranganMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {no};
  @override
  PembayaranRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PembayaranRow(
      no: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}NO'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}TANGGAL'],
      )!,
      noTrans: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}NOTRANS'],
      )!,
      kode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}KODE'],
      )!,
      pinjaman: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}PINJAMAN'],
      )!,
      setoran: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}SETORAN'],
      )!,
      sisa: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}SISA'],
      )!,
      keterangan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}KETERANGAN'],
      )!,
    );
  }

  @override
  $PembayaranTableTable createAlias(String alias) {
    return $PembayaranTableTable(attachedDatabase, alias);
  }
}

class PembayaranRow extends DataClass implements Insertable<PembayaranRow> {
  final String no;
  final String tanggal;
  final String noTrans;
  final int kode;
  final int pinjaman;
  final int setoran;
  final int sisa;
  final String keterangan;
  const PembayaranRow({
    required this.no,
    required this.tanggal,
    required this.noTrans,
    required this.kode,
    required this.pinjaman,
    required this.setoran,
    required this.sisa,
    required this.keterangan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['NO'] = Variable<String>(no);
    map['TANGGAL'] = Variable<String>(tanggal);
    map['NOTRANS'] = Variable<String>(noTrans);
    map['KODE'] = Variable<int>(kode);
    map['PINJAMAN'] = Variable<int>(pinjaman);
    map['SETORAN'] = Variable<int>(setoran);
    map['SISA'] = Variable<int>(sisa);
    map['KETERANGAN'] = Variable<String>(keterangan);
    return map;
  }

  PembayaranTableCompanion toCompanion(bool nullToAbsent) {
    return PembayaranTableCompanion(
      no: Value(no),
      tanggal: Value(tanggal),
      noTrans: Value(noTrans),
      kode: Value(kode),
      pinjaman: Value(pinjaman),
      setoran: Value(setoran),
      sisa: Value(sisa),
      keterangan: Value(keterangan),
    );
  }

  factory PembayaranRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PembayaranRow(
      no: serializer.fromJson<String>(json['no']),
      tanggal: serializer.fromJson<String>(json['tanggal']),
      noTrans: serializer.fromJson<String>(json['noTrans']),
      kode: serializer.fromJson<int>(json['kode']),
      pinjaman: serializer.fromJson<int>(json['pinjaman']),
      setoran: serializer.fromJson<int>(json['setoran']),
      sisa: serializer.fromJson<int>(json['sisa']),
      keterangan: serializer.fromJson<String>(json['keterangan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'no': serializer.toJson<String>(no),
      'tanggal': serializer.toJson<String>(tanggal),
      'noTrans': serializer.toJson<String>(noTrans),
      'kode': serializer.toJson<int>(kode),
      'pinjaman': serializer.toJson<int>(pinjaman),
      'setoran': serializer.toJson<int>(setoran),
      'sisa': serializer.toJson<int>(sisa),
      'keterangan': serializer.toJson<String>(keterangan),
    };
  }

  PembayaranRow copyWith({
    String? no,
    String? tanggal,
    String? noTrans,
    int? kode,
    int? pinjaman,
    int? setoran,
    int? sisa,
    String? keterangan,
  }) => PembayaranRow(
    no: no ?? this.no,
    tanggal: tanggal ?? this.tanggal,
    noTrans: noTrans ?? this.noTrans,
    kode: kode ?? this.kode,
    pinjaman: pinjaman ?? this.pinjaman,
    setoran: setoran ?? this.setoran,
    sisa: sisa ?? this.sisa,
    keterangan: keterangan ?? this.keterangan,
  );
  PembayaranRow copyWithCompanion(PembayaranTableCompanion data) {
    return PembayaranRow(
      no: data.no.present ? data.no.value : this.no,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      noTrans: data.noTrans.present ? data.noTrans.value : this.noTrans,
      kode: data.kode.present ? data.kode.value : this.kode,
      pinjaman: data.pinjaman.present ? data.pinjaman.value : this.pinjaman,
      setoran: data.setoran.present ? data.setoran.value : this.setoran,
      sisa: data.sisa.present ? data.sisa.value : this.sisa,
      keterangan: data.keterangan.present
          ? data.keterangan.value
          : this.keterangan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PembayaranRow(')
          ..write('no: $no, ')
          ..write('tanggal: $tanggal, ')
          ..write('noTrans: $noTrans, ')
          ..write('kode: $kode, ')
          ..write('pinjaman: $pinjaman, ')
          ..write('setoran: $setoran, ')
          ..write('sisa: $sisa, ')
          ..write('keterangan: $keterangan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    no,
    tanggal,
    noTrans,
    kode,
    pinjaman,
    setoran,
    sisa,
    keterangan,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PembayaranRow &&
          other.no == this.no &&
          other.tanggal == this.tanggal &&
          other.noTrans == this.noTrans &&
          other.kode == this.kode &&
          other.pinjaman == this.pinjaman &&
          other.setoran == this.setoran &&
          other.sisa == this.sisa &&
          other.keterangan == this.keterangan);
}

class PembayaranTableCompanion extends UpdateCompanion<PembayaranRow> {
  final Value<String> no;
  final Value<String> tanggal;
  final Value<String> noTrans;
  final Value<int> kode;
  final Value<int> pinjaman;
  final Value<int> setoran;
  final Value<int> sisa;
  final Value<String> keterangan;
  final Value<int> rowid;
  const PembayaranTableCompanion({
    this.no = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.noTrans = const Value.absent(),
    this.kode = const Value.absent(),
    this.pinjaman = const Value.absent(),
    this.setoran = const Value.absent(),
    this.sisa = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PembayaranTableCompanion.insert({
    required String no,
    required String tanggal,
    required String noTrans,
    required int kode,
    required int pinjaman,
    required int setoran,
    required int sisa,
    required String keterangan,
    this.rowid = const Value.absent(),
  }) : no = Value(no),
       tanggal = Value(tanggal),
       noTrans = Value(noTrans),
       kode = Value(kode),
       pinjaman = Value(pinjaman),
       setoran = Value(setoran),
       sisa = Value(sisa),
       keterangan = Value(keterangan);
  static Insertable<PembayaranRow> custom({
    Expression<String>? no,
    Expression<String>? tanggal,
    Expression<String>? noTrans,
    Expression<int>? kode,
    Expression<int>? pinjaman,
    Expression<int>? setoran,
    Expression<int>? sisa,
    Expression<String>? keterangan,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (no != null) 'NO': no,
      if (tanggal != null) 'TANGGAL': tanggal,
      if (noTrans != null) 'NOTRANS': noTrans,
      if (kode != null) 'KODE': kode,
      if (pinjaman != null) 'PINJAMAN': pinjaman,
      if (setoran != null) 'SETORAN': setoran,
      if (sisa != null) 'SISA': sisa,
      if (keterangan != null) 'KETERANGAN': keterangan,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PembayaranTableCompanion copyWith({
    Value<String>? no,
    Value<String>? tanggal,
    Value<String>? noTrans,
    Value<int>? kode,
    Value<int>? pinjaman,
    Value<int>? setoran,
    Value<int>? sisa,
    Value<String>? keterangan,
    Value<int>? rowid,
  }) {
    return PembayaranTableCompanion(
      no: no ?? this.no,
      tanggal: tanggal ?? this.tanggal,
      noTrans: noTrans ?? this.noTrans,
      kode: kode ?? this.kode,
      pinjaman: pinjaman ?? this.pinjaman,
      setoran: setoran ?? this.setoran,
      sisa: sisa ?? this.sisa,
      keterangan: keterangan ?? this.keterangan,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (no.present) {
      map['NO'] = Variable<String>(no.value);
    }
    if (tanggal.present) {
      map['TANGGAL'] = Variable<String>(tanggal.value);
    }
    if (noTrans.present) {
      map['NOTRANS'] = Variable<String>(noTrans.value);
    }
    if (kode.present) {
      map['KODE'] = Variable<int>(kode.value);
    }
    if (pinjaman.present) {
      map['PINJAMAN'] = Variable<int>(pinjaman.value);
    }
    if (setoran.present) {
      map['SETORAN'] = Variable<int>(setoran.value);
    }
    if (sisa.present) {
      map['SISA'] = Variable<int>(sisa.value);
    }
    if (keterangan.present) {
      map['KETERANGAN'] = Variable<String>(keterangan.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PembayaranTableCompanion(')
          ..write('no: $no, ')
          ..write('tanggal: $tanggal, ')
          ..write('noTrans: $noTrans, ')
          ..write('kode: $kode, ')
          ..write('pinjaman: $pinjaman, ')
          ..write('setoran: $setoran, ')
          ..write('sisa: $sisa, ')
          ..write('keterangan: $keterangan, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingTableTable extends SettingTable
    with TableInfo<$SettingTableTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'USERNAME',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passwordHashMeta = const VerificationMeta(
    'passwordHash',
  );
  @override
  late final GeneratedColumn<String> passwordHash = GeneratedColumn<String>(
    'PASSWORD_HASH',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passwordSaltMeta = const VerificationMeta(
    'passwordSalt',
  );
  @override
  late final GeneratedColumn<String> passwordSalt = GeneratedColumn<String>(
    'PASSWORD_SALT',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _animasiMeta = const VerificationMeta(
    'animasi',
  );
  @override
  late final GeneratedColumn<int> animasi = GeneratedColumn<int>(
    'ANIMASI',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _bgroundMeta = const VerificationMeta(
    'bground',
  );
  @override
  late final GeneratedColumn<String> bground = GeneratedColumn<String>(
    'BGROUND',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _alamatMeta = const VerificationMeta('alamat');
  @override
  late final GeneratedColumn<String> alamat = GeneratedColumn<String>(
    'ALAMAT',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _telponMeta = const VerificationMeta('telpon');
  @override
  late final GeneratedColumn<String> telpon = GeneratedColumn<String>(
    'TELPON',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _instansiMeta = const VerificationMeta(
    'instansi',
  );
  @override
  late final GeneratedColumn<String> instansi = GeneratedColumn<String>(
    'INSTANSI',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _logoMeta = const VerificationMeta('logo');
  @override
  late final GeneratedColumn<String> logo = GeneratedColumn<String>(
    'LOGO',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _admMeta = const VerificationMeta('adm');
  @override
  late final GeneratedColumn<int> adm = GeneratedColumn<int>(
    'ADM',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  static const VerificationMeta _bgColorMeta = const VerificationMeta(
    'bgColor',
  );
  @override
  late final GeneratedColumn<int> bgColor = GeneratedColumn<int>(
    'BGCOLOR',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _graModeMeta = const VerificationMeta(
    'graMode',
  );
  @override
  late final GeneratedColumn<int> graMode = GeneratedColumn<int>(
    'GRAMODE',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _graColorMeta = const VerificationMeta(
    'graColor',
  );
  @override
  late final GeneratedColumn<int> graColor = GeneratedColumn<int>(
    'GRACOLOR',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _foreColorMeta = const VerificationMeta(
    'foreColor',
  );
  @override
  late final GeneratedColumn<int> foreColor = GeneratedColumn<int>(
    'FORECOLOR',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formColorMeta = const VerificationMeta(
    'formColor',
  );
  @override
  late final GeneratedColumn<int> formColor = GeneratedColumn<int>(
    'FORMCOLOR',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tabWarna1Meta = const VerificationMeta(
    'tabWarna1',
  );
  @override
  late final GeneratedColumn<int> tabWarna1 = GeneratedColumn<int>(
    'TABWARNA1',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tabWarna2Meta = const VerificationMeta(
    'tabWarna2',
  );
  @override
  late final GeneratedColumn<int> tabWarna2 = GeneratedColumn<int>(
    'TABWARNA2',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tabHurufMeta = const VerificationMeta(
    'tabHuruf',
  );
  @override
  late final GeneratedColumn<int> tabHuruf = GeneratedColumn<int>(
    'TABHURUF',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _skinMeta = const VerificationMeta('skin');
  @override
  late final GeneratedColumn<String> skin = GeneratedColumn<String>(
    'SKIN',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Aura-7'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    username,
    passwordHash,
    passwordSalt,
    animasi,
    bground,
    alamat,
    telpon,
    instansi,
    logo,
    adm,
    bgColor,
    graMode,
    graColor,
    foreColor,
    formColor,
    tabWarna1,
    tabWarna2,
    tabHuruf,
    skin,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'SETTING';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('USERNAME')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['USERNAME']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('PASSWORD_HASH')) {
      context.handle(
        _passwordHashMeta,
        passwordHash.isAcceptableOrUnknown(
          data['PASSWORD_HASH']!,
          _passwordHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passwordHashMeta);
    }
    if (data.containsKey('PASSWORD_SALT')) {
      context.handle(
        _passwordSaltMeta,
        passwordSalt.isAcceptableOrUnknown(
          data['PASSWORD_SALT']!,
          _passwordSaltMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passwordSaltMeta);
    }
    if (data.containsKey('ANIMASI')) {
      context.handle(
        _animasiMeta,
        animasi.isAcceptableOrUnknown(data['ANIMASI']!, _animasiMeta),
      );
    }
    if (data.containsKey('BGROUND')) {
      context.handle(
        _bgroundMeta,
        bground.isAcceptableOrUnknown(data['BGROUND']!, _bgroundMeta),
      );
    }
    if (data.containsKey('ALAMAT')) {
      context.handle(
        _alamatMeta,
        alamat.isAcceptableOrUnknown(data['ALAMAT']!, _alamatMeta),
      );
    }
    if (data.containsKey('TELPON')) {
      context.handle(
        _telponMeta,
        telpon.isAcceptableOrUnknown(data['TELPON']!, _telponMeta),
      );
    }
    if (data.containsKey('INSTANSI')) {
      context.handle(
        _instansiMeta,
        instansi.isAcceptableOrUnknown(data['INSTANSI']!, _instansiMeta),
      );
    }
    if (data.containsKey('LOGO')) {
      context.handle(
        _logoMeta,
        logo.isAcceptableOrUnknown(data['LOGO']!, _logoMeta),
      );
    }
    if (data.containsKey('ADM')) {
      context.handle(
        _admMeta,
        adm.isAcceptableOrUnknown(data['ADM']!, _admMeta),
      );
    }
    if (data.containsKey('BGCOLOR')) {
      context.handle(
        _bgColorMeta,
        bgColor.isAcceptableOrUnknown(data['BGCOLOR']!, _bgColorMeta),
      );
    }
    if (data.containsKey('GRAMODE')) {
      context.handle(
        _graModeMeta,
        graMode.isAcceptableOrUnknown(data['GRAMODE']!, _graModeMeta),
      );
    }
    if (data.containsKey('GRACOLOR')) {
      context.handle(
        _graColorMeta,
        graColor.isAcceptableOrUnknown(data['GRACOLOR']!, _graColorMeta),
      );
    }
    if (data.containsKey('FORECOLOR')) {
      context.handle(
        _foreColorMeta,
        foreColor.isAcceptableOrUnknown(data['FORECOLOR']!, _foreColorMeta),
      );
    }
    if (data.containsKey('FORMCOLOR')) {
      context.handle(
        _formColorMeta,
        formColor.isAcceptableOrUnknown(data['FORMCOLOR']!, _formColorMeta),
      );
    }
    if (data.containsKey('TABWARNA1')) {
      context.handle(
        _tabWarna1Meta,
        tabWarna1.isAcceptableOrUnknown(data['TABWARNA1']!, _tabWarna1Meta),
      );
    }
    if (data.containsKey('TABWARNA2')) {
      context.handle(
        _tabWarna2Meta,
        tabWarna2.isAcceptableOrUnknown(data['TABWARNA2']!, _tabWarna2Meta),
      );
    }
    if (data.containsKey('TABHURUF')) {
      context.handle(
        _tabHurufMeta,
        tabHuruf.isAcceptableOrUnknown(data['TABHURUF']!, _tabHurufMeta),
      );
    }
    if (data.containsKey('SKIN')) {
      context.handle(
        _skinMeta,
        skin.isAcceptableOrUnknown(data['SKIN']!, _skinMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {username};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}USERNAME'],
      )!,
      passwordHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}PASSWORD_HASH'],
      )!,
      passwordSalt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}PASSWORD_SALT'],
      )!,
      animasi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ANIMASI'],
      )!,
      bground: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}BGROUND'],
      )!,
      alamat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ALAMAT'],
      )!,
      telpon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}TELPON'],
      )!,
      instansi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}INSTANSI'],
      )!,
      logo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}LOGO'],
      )!,
      adm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ADM'],
      )!,
      bgColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}BGCOLOR'],
      ),
      graMode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}GRAMODE'],
      ),
      graColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}GRACOLOR'],
      ),
      foreColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}FORECOLOR'],
      ),
      formColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}FORMCOLOR'],
      ),
      tabWarna1: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}TABWARNA1'],
      ),
      tabWarna2: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}TABWARNA2'],
      ),
      tabHuruf: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}TABHURUF'],
      ),
      skin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}SKIN'],
      )!,
    );
  }

  @override
  $SettingTableTable createAlias(String alias) {
    return $SettingTableTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String username;
  final String passwordHash;
  final String passwordSalt;
  final int animasi;
  final String bground;
  final String alamat;
  final String telpon;
  final String instansi;
  final String logo;
  final int adm;
  final int? bgColor;
  final int? graMode;
  final int? graColor;
  final int? foreColor;
  final int? formColor;
  final int? tabWarna1;
  final int? tabWarna2;
  final int? tabHuruf;
  final String skin;
  const SettingRow({
    required this.username,
    required this.passwordHash,
    required this.passwordSalt,
    required this.animasi,
    required this.bground,
    required this.alamat,
    required this.telpon,
    required this.instansi,
    required this.logo,
    required this.adm,
    this.bgColor,
    this.graMode,
    this.graColor,
    this.foreColor,
    this.formColor,
    this.tabWarna1,
    this.tabWarna2,
    this.tabHuruf,
    required this.skin,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['USERNAME'] = Variable<String>(username);
    map['PASSWORD_HASH'] = Variable<String>(passwordHash);
    map['PASSWORD_SALT'] = Variable<String>(passwordSalt);
    map['ANIMASI'] = Variable<int>(animasi);
    map['BGROUND'] = Variable<String>(bground);
    map['ALAMAT'] = Variable<String>(alamat);
    map['TELPON'] = Variable<String>(telpon);
    map['INSTANSI'] = Variable<String>(instansi);
    map['LOGO'] = Variable<String>(logo);
    map['ADM'] = Variable<int>(adm);
    if (!nullToAbsent || bgColor != null) {
      map['BGCOLOR'] = Variable<int>(bgColor);
    }
    if (!nullToAbsent || graMode != null) {
      map['GRAMODE'] = Variable<int>(graMode);
    }
    if (!nullToAbsent || graColor != null) {
      map['GRACOLOR'] = Variable<int>(graColor);
    }
    if (!nullToAbsent || foreColor != null) {
      map['FORECOLOR'] = Variable<int>(foreColor);
    }
    if (!nullToAbsent || formColor != null) {
      map['FORMCOLOR'] = Variable<int>(formColor);
    }
    if (!nullToAbsent || tabWarna1 != null) {
      map['TABWARNA1'] = Variable<int>(tabWarna1);
    }
    if (!nullToAbsent || tabWarna2 != null) {
      map['TABWARNA2'] = Variable<int>(tabWarna2);
    }
    if (!nullToAbsent || tabHuruf != null) {
      map['TABHURUF'] = Variable<int>(tabHuruf);
    }
    map['SKIN'] = Variable<String>(skin);
    return map;
  }

  SettingTableCompanion toCompanion(bool nullToAbsent) {
    return SettingTableCompanion(
      username: Value(username),
      passwordHash: Value(passwordHash),
      passwordSalt: Value(passwordSalt),
      animasi: Value(animasi),
      bground: Value(bground),
      alamat: Value(alamat),
      telpon: Value(telpon),
      instansi: Value(instansi),
      logo: Value(logo),
      adm: Value(adm),
      bgColor: bgColor == null && nullToAbsent
          ? const Value.absent()
          : Value(bgColor),
      graMode: graMode == null && nullToAbsent
          ? const Value.absent()
          : Value(graMode),
      graColor: graColor == null && nullToAbsent
          ? const Value.absent()
          : Value(graColor),
      foreColor: foreColor == null && nullToAbsent
          ? const Value.absent()
          : Value(foreColor),
      formColor: formColor == null && nullToAbsent
          ? const Value.absent()
          : Value(formColor),
      tabWarna1: tabWarna1 == null && nullToAbsent
          ? const Value.absent()
          : Value(tabWarna1),
      tabWarna2: tabWarna2 == null && nullToAbsent
          ? const Value.absent()
          : Value(tabWarna2),
      tabHuruf: tabHuruf == null && nullToAbsent
          ? const Value.absent()
          : Value(tabHuruf),
      skin: Value(skin),
    );
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      username: serializer.fromJson<String>(json['username']),
      passwordHash: serializer.fromJson<String>(json['passwordHash']),
      passwordSalt: serializer.fromJson<String>(json['passwordSalt']),
      animasi: serializer.fromJson<int>(json['animasi']),
      bground: serializer.fromJson<String>(json['bground']),
      alamat: serializer.fromJson<String>(json['alamat']),
      telpon: serializer.fromJson<String>(json['telpon']),
      instansi: serializer.fromJson<String>(json['instansi']),
      logo: serializer.fromJson<String>(json['logo']),
      adm: serializer.fromJson<int>(json['adm']),
      bgColor: serializer.fromJson<int?>(json['bgColor']),
      graMode: serializer.fromJson<int?>(json['graMode']),
      graColor: serializer.fromJson<int?>(json['graColor']),
      foreColor: serializer.fromJson<int?>(json['foreColor']),
      formColor: serializer.fromJson<int?>(json['formColor']),
      tabWarna1: serializer.fromJson<int?>(json['tabWarna1']),
      tabWarna2: serializer.fromJson<int?>(json['tabWarna2']),
      tabHuruf: serializer.fromJson<int?>(json['tabHuruf']),
      skin: serializer.fromJson<String>(json['skin']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'username': serializer.toJson<String>(username),
      'passwordHash': serializer.toJson<String>(passwordHash),
      'passwordSalt': serializer.toJson<String>(passwordSalt),
      'animasi': serializer.toJson<int>(animasi),
      'bground': serializer.toJson<String>(bground),
      'alamat': serializer.toJson<String>(alamat),
      'telpon': serializer.toJson<String>(telpon),
      'instansi': serializer.toJson<String>(instansi),
      'logo': serializer.toJson<String>(logo),
      'adm': serializer.toJson<int>(adm),
      'bgColor': serializer.toJson<int?>(bgColor),
      'graMode': serializer.toJson<int?>(graMode),
      'graColor': serializer.toJson<int?>(graColor),
      'foreColor': serializer.toJson<int?>(foreColor),
      'formColor': serializer.toJson<int?>(formColor),
      'tabWarna1': serializer.toJson<int?>(tabWarna1),
      'tabWarna2': serializer.toJson<int?>(tabWarna2),
      'tabHuruf': serializer.toJson<int?>(tabHuruf),
      'skin': serializer.toJson<String>(skin),
    };
  }

  SettingRow copyWith({
    String? username,
    String? passwordHash,
    String? passwordSalt,
    int? animasi,
    String? bground,
    String? alamat,
    String? telpon,
    String? instansi,
    String? logo,
    int? adm,
    Value<int?> bgColor = const Value.absent(),
    Value<int?> graMode = const Value.absent(),
    Value<int?> graColor = const Value.absent(),
    Value<int?> foreColor = const Value.absent(),
    Value<int?> formColor = const Value.absent(),
    Value<int?> tabWarna1 = const Value.absent(),
    Value<int?> tabWarna2 = const Value.absent(),
    Value<int?> tabHuruf = const Value.absent(),
    String? skin,
  }) => SettingRow(
    username: username ?? this.username,
    passwordHash: passwordHash ?? this.passwordHash,
    passwordSalt: passwordSalt ?? this.passwordSalt,
    animasi: animasi ?? this.animasi,
    bground: bground ?? this.bground,
    alamat: alamat ?? this.alamat,
    telpon: telpon ?? this.telpon,
    instansi: instansi ?? this.instansi,
    logo: logo ?? this.logo,
    adm: adm ?? this.adm,
    bgColor: bgColor.present ? bgColor.value : this.bgColor,
    graMode: graMode.present ? graMode.value : this.graMode,
    graColor: graColor.present ? graColor.value : this.graColor,
    foreColor: foreColor.present ? foreColor.value : this.foreColor,
    formColor: formColor.present ? formColor.value : this.formColor,
    tabWarna1: tabWarna1.present ? tabWarna1.value : this.tabWarna1,
    tabWarna2: tabWarna2.present ? tabWarna2.value : this.tabWarna2,
    tabHuruf: tabHuruf.present ? tabHuruf.value : this.tabHuruf,
    skin: skin ?? this.skin,
  );
  SettingRow copyWithCompanion(SettingTableCompanion data) {
    return SettingRow(
      username: data.username.present ? data.username.value : this.username,
      passwordHash: data.passwordHash.present
          ? data.passwordHash.value
          : this.passwordHash,
      passwordSalt: data.passwordSalt.present
          ? data.passwordSalt.value
          : this.passwordSalt,
      animasi: data.animasi.present ? data.animasi.value : this.animasi,
      bground: data.bground.present ? data.bground.value : this.bground,
      alamat: data.alamat.present ? data.alamat.value : this.alamat,
      telpon: data.telpon.present ? data.telpon.value : this.telpon,
      instansi: data.instansi.present ? data.instansi.value : this.instansi,
      logo: data.logo.present ? data.logo.value : this.logo,
      adm: data.adm.present ? data.adm.value : this.adm,
      bgColor: data.bgColor.present ? data.bgColor.value : this.bgColor,
      graMode: data.graMode.present ? data.graMode.value : this.graMode,
      graColor: data.graColor.present ? data.graColor.value : this.graColor,
      foreColor: data.foreColor.present ? data.foreColor.value : this.foreColor,
      formColor: data.formColor.present ? data.formColor.value : this.formColor,
      tabWarna1: data.tabWarna1.present ? data.tabWarna1.value : this.tabWarna1,
      tabWarna2: data.tabWarna2.present ? data.tabWarna2.value : this.tabWarna2,
      tabHuruf: data.tabHuruf.present ? data.tabHuruf.value : this.tabHuruf,
      skin: data.skin.present ? data.skin.value : this.skin,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('username: $username, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('passwordSalt: $passwordSalt, ')
          ..write('animasi: $animasi, ')
          ..write('bground: $bground, ')
          ..write('alamat: $alamat, ')
          ..write('telpon: $telpon, ')
          ..write('instansi: $instansi, ')
          ..write('logo: $logo, ')
          ..write('adm: $adm, ')
          ..write('bgColor: $bgColor, ')
          ..write('graMode: $graMode, ')
          ..write('graColor: $graColor, ')
          ..write('foreColor: $foreColor, ')
          ..write('formColor: $formColor, ')
          ..write('tabWarna1: $tabWarna1, ')
          ..write('tabWarna2: $tabWarna2, ')
          ..write('tabHuruf: $tabHuruf, ')
          ..write('skin: $skin')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    username,
    passwordHash,
    passwordSalt,
    animasi,
    bground,
    alamat,
    telpon,
    instansi,
    logo,
    adm,
    bgColor,
    graMode,
    graColor,
    foreColor,
    formColor,
    tabWarna1,
    tabWarna2,
    tabHuruf,
    skin,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.username == this.username &&
          other.passwordHash == this.passwordHash &&
          other.passwordSalt == this.passwordSalt &&
          other.animasi == this.animasi &&
          other.bground == this.bground &&
          other.alamat == this.alamat &&
          other.telpon == this.telpon &&
          other.instansi == this.instansi &&
          other.logo == this.logo &&
          other.adm == this.adm &&
          other.bgColor == this.bgColor &&
          other.graMode == this.graMode &&
          other.graColor == this.graColor &&
          other.foreColor == this.foreColor &&
          other.formColor == this.formColor &&
          other.tabWarna1 == this.tabWarna1 &&
          other.tabWarna2 == this.tabWarna2 &&
          other.tabHuruf == this.tabHuruf &&
          other.skin == this.skin);
}

class SettingTableCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> username;
  final Value<String> passwordHash;
  final Value<String> passwordSalt;
  final Value<int> animasi;
  final Value<String> bground;
  final Value<String> alamat;
  final Value<String> telpon;
  final Value<String> instansi;
  final Value<String> logo;
  final Value<int> adm;
  final Value<int?> bgColor;
  final Value<int?> graMode;
  final Value<int?> graColor;
  final Value<int?> foreColor;
  final Value<int?> formColor;
  final Value<int?> tabWarna1;
  final Value<int?> tabWarna2;
  final Value<int?> tabHuruf;
  final Value<String> skin;
  final Value<int> rowid;
  const SettingTableCompanion({
    this.username = const Value.absent(),
    this.passwordHash = const Value.absent(),
    this.passwordSalt = const Value.absent(),
    this.animasi = const Value.absent(),
    this.bground = const Value.absent(),
    this.alamat = const Value.absent(),
    this.telpon = const Value.absent(),
    this.instansi = const Value.absent(),
    this.logo = const Value.absent(),
    this.adm = const Value.absent(),
    this.bgColor = const Value.absent(),
    this.graMode = const Value.absent(),
    this.graColor = const Value.absent(),
    this.foreColor = const Value.absent(),
    this.formColor = const Value.absent(),
    this.tabWarna1 = const Value.absent(),
    this.tabWarna2 = const Value.absent(),
    this.tabHuruf = const Value.absent(),
    this.skin = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingTableCompanion.insert({
    required String username,
    required String passwordHash,
    required String passwordSalt,
    this.animasi = const Value.absent(),
    this.bground = const Value.absent(),
    this.alamat = const Value.absent(),
    this.telpon = const Value.absent(),
    this.instansi = const Value.absent(),
    this.logo = const Value.absent(),
    this.adm = const Value.absent(),
    this.bgColor = const Value.absent(),
    this.graMode = const Value.absent(),
    this.graColor = const Value.absent(),
    this.foreColor = const Value.absent(),
    this.formColor = const Value.absent(),
    this.tabWarna1 = const Value.absent(),
    this.tabWarna2 = const Value.absent(),
    this.tabHuruf = const Value.absent(),
    this.skin = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : username = Value(username),
       passwordHash = Value(passwordHash),
       passwordSalt = Value(passwordSalt);
  static Insertable<SettingRow> custom({
    Expression<String>? username,
    Expression<String>? passwordHash,
    Expression<String>? passwordSalt,
    Expression<int>? animasi,
    Expression<String>? bground,
    Expression<String>? alamat,
    Expression<String>? telpon,
    Expression<String>? instansi,
    Expression<String>? logo,
    Expression<int>? adm,
    Expression<int>? bgColor,
    Expression<int>? graMode,
    Expression<int>? graColor,
    Expression<int>? foreColor,
    Expression<int>? formColor,
    Expression<int>? tabWarna1,
    Expression<int>? tabWarna2,
    Expression<int>? tabHuruf,
    Expression<String>? skin,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (username != null) 'USERNAME': username,
      if (passwordHash != null) 'PASSWORD_HASH': passwordHash,
      if (passwordSalt != null) 'PASSWORD_SALT': passwordSalt,
      if (animasi != null) 'ANIMASI': animasi,
      if (bground != null) 'BGROUND': bground,
      if (alamat != null) 'ALAMAT': alamat,
      if (telpon != null) 'TELPON': telpon,
      if (instansi != null) 'INSTANSI': instansi,
      if (logo != null) 'LOGO': logo,
      if (adm != null) 'ADM': adm,
      if (bgColor != null) 'BGCOLOR': bgColor,
      if (graMode != null) 'GRAMODE': graMode,
      if (graColor != null) 'GRACOLOR': graColor,
      if (foreColor != null) 'FORECOLOR': foreColor,
      if (formColor != null) 'FORMCOLOR': formColor,
      if (tabWarna1 != null) 'TABWARNA1': tabWarna1,
      if (tabWarna2 != null) 'TABWARNA2': tabWarna2,
      if (tabHuruf != null) 'TABHURUF': tabHuruf,
      if (skin != null) 'SKIN': skin,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingTableCompanion copyWith({
    Value<String>? username,
    Value<String>? passwordHash,
    Value<String>? passwordSalt,
    Value<int>? animasi,
    Value<String>? bground,
    Value<String>? alamat,
    Value<String>? telpon,
    Value<String>? instansi,
    Value<String>? logo,
    Value<int>? adm,
    Value<int?>? bgColor,
    Value<int?>? graMode,
    Value<int?>? graColor,
    Value<int?>? foreColor,
    Value<int?>? formColor,
    Value<int?>? tabWarna1,
    Value<int?>? tabWarna2,
    Value<int?>? tabHuruf,
    Value<String>? skin,
    Value<int>? rowid,
  }) {
    return SettingTableCompanion(
      username: username ?? this.username,
      passwordHash: passwordHash ?? this.passwordHash,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      animasi: animasi ?? this.animasi,
      bground: bground ?? this.bground,
      alamat: alamat ?? this.alamat,
      telpon: telpon ?? this.telpon,
      instansi: instansi ?? this.instansi,
      logo: logo ?? this.logo,
      adm: adm ?? this.adm,
      bgColor: bgColor ?? this.bgColor,
      graMode: graMode ?? this.graMode,
      graColor: graColor ?? this.graColor,
      foreColor: foreColor ?? this.foreColor,
      formColor: formColor ?? this.formColor,
      tabWarna1: tabWarna1 ?? this.tabWarna1,
      tabWarna2: tabWarna2 ?? this.tabWarna2,
      tabHuruf: tabHuruf ?? this.tabHuruf,
      skin: skin ?? this.skin,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (username.present) {
      map['USERNAME'] = Variable<String>(username.value);
    }
    if (passwordHash.present) {
      map['PASSWORD_HASH'] = Variable<String>(passwordHash.value);
    }
    if (passwordSalt.present) {
      map['PASSWORD_SALT'] = Variable<String>(passwordSalt.value);
    }
    if (animasi.present) {
      map['ANIMASI'] = Variable<int>(animasi.value);
    }
    if (bground.present) {
      map['BGROUND'] = Variable<String>(bground.value);
    }
    if (alamat.present) {
      map['ALAMAT'] = Variable<String>(alamat.value);
    }
    if (telpon.present) {
      map['TELPON'] = Variable<String>(telpon.value);
    }
    if (instansi.present) {
      map['INSTANSI'] = Variable<String>(instansi.value);
    }
    if (logo.present) {
      map['LOGO'] = Variable<String>(logo.value);
    }
    if (adm.present) {
      map['ADM'] = Variable<int>(adm.value);
    }
    if (bgColor.present) {
      map['BGCOLOR'] = Variable<int>(bgColor.value);
    }
    if (graMode.present) {
      map['GRAMODE'] = Variable<int>(graMode.value);
    }
    if (graColor.present) {
      map['GRACOLOR'] = Variable<int>(graColor.value);
    }
    if (foreColor.present) {
      map['FORECOLOR'] = Variable<int>(foreColor.value);
    }
    if (formColor.present) {
      map['FORMCOLOR'] = Variable<int>(formColor.value);
    }
    if (tabWarna1.present) {
      map['TABWARNA1'] = Variable<int>(tabWarna1.value);
    }
    if (tabWarna2.present) {
      map['TABWARNA2'] = Variable<int>(tabWarna2.value);
    }
    if (tabHuruf.present) {
      map['TABHURUF'] = Variable<int>(tabHuruf.value);
    }
    if (skin.present) {
      map['SKIN'] = Variable<String>(skin.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingTableCompanion(')
          ..write('username: $username, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('passwordSalt: $passwordSalt, ')
          ..write('animasi: $animasi, ')
          ..write('bground: $bground, ')
          ..write('alamat: $alamat, ')
          ..write('telpon: $telpon, ')
          ..write('instansi: $instansi, ')
          ..write('logo: $logo, ')
          ..write('adm: $adm, ')
          ..write('bgColor: $bgColor, ')
          ..write('graMode: $graMode, ')
          ..write('graColor: $graColor, ')
          ..write('foreColor: $foreColor, ')
          ..write('formColor: $formColor, ')
          ..write('tabWarna1: $tabWarna1, ')
          ..write('tabWarna2: $tabWarna2, ')
          ..write('tabHuruf: $tabHuruf, ')
          ..write('skin: $skin, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $KelasTableTable kelasTable = $KelasTableTable(this);
  late final $NasabahTableTable nasabahTable = $NasabahTableTable(this);
  late final $TransaksiTableTable transaksiTable = $TransaksiTableTable(this);
  late final $BankTableTable bankTable = $BankTableTable(this);
  late final $PeminjamTableTable peminjamTable = $PeminjamTableTable(this);
  late final $PinjamanTableTable pinjamanTable = $PinjamanTableTable(this);
  late final $PembayaranTableTable pembayaranTable = $PembayaranTableTable(
    this,
  );
  late final $SettingTableTable settingTable = $SettingTableTable(this);
  late final Index ixNasabahNama = Index(
    'ix_nasabah_nama',
    'CREATE INDEX ix_nasabah_nama ON NASABAH (NAMA)',
  );
  late final Index ixTrxNomor = Index(
    'ix_trx_nomor',
    'CREATE INDEX ix_trx_nomor ON TRANSAKSI (NOMOR, URUT)',
  );
  late final Index ixTrxTgl = Index(
    'ix_trx_tgl',
    'CREATE INDEX ix_trx_tgl ON TRANSAKSI (TANGGAL)',
  );
  late final KelasDao kelasDao = KelasDao(this as AppDatabase);
  late final NasabahDao nasabahDao = NasabahDao(this as AppDatabase);
  late final TransaksiDao transaksiDao = TransaksiDao(this as AppDatabase);
  late final BankDao bankDao = BankDao(this as AppDatabase);
  late final PeminjamDao peminjamDao = PeminjamDao(this as AppDatabase);
  late final PinjamanDao pinjamanDao = PinjamanDao(this as AppDatabase);
  late final PembayaranDao pembayaranDao = PembayaranDao(this as AppDatabase);
  late final SettingDao settingDao = SettingDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    kelasTable,
    nasabahTable,
    transaksiTable,
    bankTable,
    peminjamTable,
    pinjamanTable,
    pembayaranTable,
    settingTable,
    ixNasabahNama,
    ixTrxNomor,
    ixTrxTgl,
  ];
}

typedef $$KelasTableTableCreateCompanionBuilder = KelasTableCompanion Function({
  Value<int> kode,
  required String kelas,
});
typedef $$KelasTableTableUpdateCompanionBuilder = KelasTableCompanion Function({
  Value<int> kode,
  Value<String> kelas,
});

class $$KelasTableTableFilterComposer
    extends Composer<_$AppDatabase, $KelasTableTable> {
  $$KelasTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get kode => $composableBuilder(
    column: $table.kode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kelas => $composableBuilder(
    column: $table.kelas,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KelasTableTableOrderingComposer
    extends Composer<_$AppDatabase, $KelasTableTable> {
  $$KelasTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get kode => $composableBuilder(
    column: $table.kode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kelas => $composableBuilder(
    column: $table.kelas,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KelasTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $KelasTableTable> {
  $$KelasTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get kode =>
      $composableBuilder(column: $table.kode, builder: (column) => column);

  GeneratedColumn<String> get kelas =>
      $composableBuilder(column: $table.kelas, builder: (column) => column);
}

class $$KelasTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KelasTableTable,
          KelasRow,
          $$KelasTableTableFilterComposer,
          $$KelasTableTableOrderingComposer,
          $$KelasTableTableAnnotationComposer,
          $$KelasTableTableCreateCompanionBuilder,
          $$KelasTableTableUpdateCompanionBuilder,
          (KelasRow, BaseReferences<_$AppDatabase, $KelasTableTable, KelasRow>),
          KelasRow,
          PrefetchHooks Function()
        > {
  $$KelasTableTableTableManager(_$AppDatabase db, $KelasTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KelasTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KelasTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KelasTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> kode = const Value.absent(),
            Value<String> kelas = const Value.absent(),
          }) => KelasTableCompanion(kode: kode, kelas: kelas),
          createCompanionCallback: ({
            Value<int> kode = const Value.absent(),
            required String kelas,
          }) => KelasTableCompanion.insert(kode: kode, kelas: kelas),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KelasTableTable, KelasRow>(table),
                  BaseReferences<_$AppDatabase, $KelasTableTable, KelasRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KelasTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KelasTableTable,
      KelasRow,
      $$KelasTableTableFilterComposer,
      $$KelasTableTableOrderingComposer,
      $$KelasTableTableAnnotationComposer,
      $$KelasTableTableCreateCompanionBuilder,
      $$KelasTableTableUpdateCompanionBuilder,
      (KelasRow, BaseReferences<_$AppDatabase, $KelasTableTable, KelasRow>),
      KelasRow,
      PrefetchHooks Function()
    >;
typedef $$NasabahTableTableCreateCompanionBuilder =
    NasabahTableCompanion Function({
      Value<int> nomor,
      required String nama,
      Value<String> kelas,
      Value<String> alamat,
      Value<int> saldo,
    });
typedef $$NasabahTableTableUpdateCompanionBuilder =
    NasabahTableCompanion Function({
      Value<int> nomor,
      Value<String> nama,
      Value<String> kelas,
      Value<String> alamat,
      Value<int> saldo,
    });

class $$NasabahTableTableFilterComposer
    extends Composer<_$AppDatabase, $NasabahTableTable> {
  $$NasabahTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get nomor => $composableBuilder(
    column: $table.nomor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kelas => $composableBuilder(
    column: $table.kelas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alamat => $composableBuilder(
    column: $table.alamat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saldo => $composableBuilder(
    column: $table.saldo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NasabahTableTableOrderingComposer
    extends Composer<_$AppDatabase, $NasabahTableTable> {
  $$NasabahTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get nomor => $composableBuilder(
    column: $table.nomor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kelas => $composableBuilder(
    column: $table.kelas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alamat => $composableBuilder(
    column: $table.alamat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saldo => $composableBuilder(
    column: $table.saldo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NasabahTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $NasabahTableTable> {
  $$NasabahTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get nomor =>
      $composableBuilder(column: $table.nomor, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<String> get kelas =>
      $composableBuilder(column: $table.kelas, builder: (column) => column);

  GeneratedColumn<String> get alamat =>
      $composableBuilder(column: $table.alamat, builder: (column) => column);

  GeneratedColumn<int> get saldo =>
      $composableBuilder(column: $table.saldo, builder: (column) => column);
}

class $$NasabahTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NasabahTableTable,
          NasabahRow,
          $$NasabahTableTableFilterComposer,
          $$NasabahTableTableOrderingComposer,
          $$NasabahTableTableAnnotationComposer,
          $$NasabahTableTableCreateCompanionBuilder,
          $$NasabahTableTableUpdateCompanionBuilder,
          (
            NasabahRow,
            BaseReferences<_$AppDatabase, $NasabahTableTable, NasabahRow>,
          ),
          NasabahRow,
          PrefetchHooks Function()
        > {
  $$NasabahTableTableTableManager(_$AppDatabase db, $NasabahTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NasabahTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NasabahTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NasabahTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> nomor = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<String> kelas = const Value.absent(),
                Value<String> alamat = const Value.absent(),
                Value<int> saldo = const Value.absent(),
              }) => NasabahTableCompanion(
                nomor: nomor,
                nama: nama,
                kelas: kelas,
                alamat: alamat,
                saldo: saldo,
              ),
          createCompanionCallback:
              ({
                Value<int> nomor = const Value.absent(),
                required String nama,
                Value<String> kelas = const Value.absent(),
                Value<String> alamat = const Value.absent(),
                Value<int> saldo = const Value.absent(),
              }) => NasabahTableCompanion.insert(
                nomor: nomor,
                nama: nama,
                kelas: kelas,
                alamat: alamat,
                saldo: saldo,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NasabahTableTable, NasabahRow>(table),
                  BaseReferences<_$AppDatabase, $NasabahTableTable, NasabahRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NasabahTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NasabahTableTable,
      NasabahRow,
      $$NasabahTableTableFilterComposer,
      $$NasabahTableTableOrderingComposer,
      $$NasabahTableTableAnnotationComposer,
      $$NasabahTableTableCreateCompanionBuilder,
      $$NasabahTableTableUpdateCompanionBuilder,
      (
        NasabahRow,
        BaseReferences<_$AppDatabase, $NasabahTableTable, NasabahRow>,
      ),
      NasabahRow,
      PrefetchHooks Function()
    >;
typedef $$TransaksiTableTableCreateCompanionBuilder =
    TransaksiTableCompanion Function({
      Value<int> id,
      required String tanggal,
      required int nomor,
      required String kelas,
      required String urut,
      required String trx,
      Value<int> setor,
      Value<int> ambil,
      required int saldo,
      Value<String> teller,
    });
typedef $$TransaksiTableTableUpdateCompanionBuilder =
    TransaksiTableCompanion Function({
      Value<int> id,
      Value<String> tanggal,
      Value<int> nomor,
      Value<String> kelas,
      Value<String> urut,
      Value<String> trx,
      Value<int> setor,
      Value<int> ambil,
      Value<int> saldo,
      Value<String> teller,
    });

class $$TransaksiTableTableFilterComposer
    extends Composer<_$AppDatabase, $TransaksiTableTable> {
  $$TransaksiTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nomor => $composableBuilder(
    column: $table.nomor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kelas => $composableBuilder(
    column: $table.kelas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get urut => $composableBuilder(
    column: $table.urut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trx => $composableBuilder(
    column: $table.trx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setor => $composableBuilder(
    column: $table.setor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ambil => $composableBuilder(
    column: $table.ambil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saldo => $composableBuilder(
    column: $table.saldo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get teller => $composableBuilder(
    column: $table.teller,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransaksiTableTableOrderingComposer
    extends Composer<_$AppDatabase, $TransaksiTableTable> {
  $$TransaksiTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nomor => $composableBuilder(
    column: $table.nomor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kelas => $composableBuilder(
    column: $table.kelas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get urut => $composableBuilder(
    column: $table.urut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trx => $composableBuilder(
    column: $table.trx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setor => $composableBuilder(
    column: $table.setor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ambil => $composableBuilder(
    column: $table.ambil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saldo => $composableBuilder(
    column: $table.saldo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get teller => $composableBuilder(
    column: $table.teller,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransaksiTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransaksiTableTable> {
  $$TransaksiTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<int> get nomor =>
      $composableBuilder(column: $table.nomor, builder: (column) => column);

  GeneratedColumn<String> get kelas =>
      $composableBuilder(column: $table.kelas, builder: (column) => column);

  GeneratedColumn<String> get urut =>
      $composableBuilder(column: $table.urut, builder: (column) => column);

  GeneratedColumn<String> get trx =>
      $composableBuilder(column: $table.trx, builder: (column) => column);

  GeneratedColumn<int> get setor =>
      $composableBuilder(column: $table.setor, builder: (column) => column);

  GeneratedColumn<int> get ambil =>
      $composableBuilder(column: $table.ambil, builder: (column) => column);

  GeneratedColumn<int> get saldo =>
      $composableBuilder(column: $table.saldo, builder: (column) => column);

  GeneratedColumn<String> get teller =>
      $composableBuilder(column: $table.teller, builder: (column) => column);
}

class $$TransaksiTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransaksiTableTable,
          TransaksiRow,
          $$TransaksiTableTableFilterComposer,
          $$TransaksiTableTableOrderingComposer,
          $$TransaksiTableTableAnnotationComposer,
          $$TransaksiTableTableCreateCompanionBuilder,
          $$TransaksiTableTableUpdateCompanionBuilder,
          (
            TransaksiRow,
            BaseReferences<_$AppDatabase, $TransaksiTableTable, TransaksiRow>,
          ),
          TransaksiRow,
          PrefetchHooks Function()
        > {
  $$TransaksiTableTableTableManager(
    _$AppDatabase db,
    $TransaksiTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransaksiTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransaksiTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransaksiTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tanggal = const Value.absent(),
                Value<int> nomor = const Value.absent(),
                Value<String> kelas = const Value.absent(),
                Value<String> urut = const Value.absent(),
                Value<String> trx = const Value.absent(),
                Value<int> setor = const Value.absent(),
                Value<int> ambil = const Value.absent(),
                Value<int> saldo = const Value.absent(),
                Value<String> teller = const Value.absent(),
              }) => TransaksiTableCompanion(
                id: id,
                tanggal: tanggal,
                nomor: nomor,
                kelas: kelas,
                urut: urut,
                trx: trx,
                setor: setor,
                ambil: ambil,
                saldo: saldo,
                teller: teller,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String tanggal,
                required int nomor,
                required String kelas,
                required String urut,
                required String trx,
                Value<int> setor = const Value.absent(),
                Value<int> ambil = const Value.absent(),
                required int saldo,
                Value<String> teller = const Value.absent(),
              }) => TransaksiTableCompanion.insert(
                id: id,
                tanggal: tanggal,
                nomor: nomor,
                kelas: kelas,
                urut: urut,
                trx: trx,
                setor: setor,
                ambil: ambil,
                saldo: saldo,
                teller: teller,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransaksiTableTable, TransaksiRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TransaksiTableTable,
                    TransaksiRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransaksiTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransaksiTableTable,
      TransaksiRow,
      $$TransaksiTableTableFilterComposer,
      $$TransaksiTableTableOrderingComposer,
      $$TransaksiTableTableAnnotationComposer,
      $$TransaksiTableTableCreateCompanionBuilder,
      $$TransaksiTableTableUpdateCompanionBuilder,
      (
        TransaksiRow,
        BaseReferences<_$AppDatabase, $TransaksiTableTable, TransaksiRow>,
      ),
      TransaksiRow,
      PrefetchHooks Function()
    >;
typedef $$BankTableTableCreateCompanionBuilder = BankTableCompanion Function({
  Value<int> no,
  required String tanggal,
  required String kode,
  Value<int> setor,
  Value<int> ambil,
  required int saldo,
});
typedef $$BankTableTableUpdateCompanionBuilder = BankTableCompanion Function({
  Value<int> no,
  Value<String> tanggal,
  Value<String> kode,
  Value<int> setor,
  Value<int> ambil,
  Value<int> saldo,
});

class $$BankTableTableFilterComposer
    extends Composer<_$AppDatabase, $BankTableTable> {
  $$BankTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get no => $composableBuilder(
    column: $table.no,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kode => $composableBuilder(
    column: $table.kode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setor => $composableBuilder(
    column: $table.setor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ambil => $composableBuilder(
    column: $table.ambil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saldo => $composableBuilder(
    column: $table.saldo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BankTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BankTableTable> {
  $$BankTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get no => $composableBuilder(
    column: $table.no,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kode => $composableBuilder(
    column: $table.kode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setor => $composableBuilder(
    column: $table.setor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ambil => $composableBuilder(
    column: $table.ambil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saldo => $composableBuilder(
    column: $table.saldo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BankTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BankTableTable> {
  $$BankTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get no =>
      $composableBuilder(column: $table.no, builder: (column) => column);

  GeneratedColumn<String> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<String> get kode =>
      $composableBuilder(column: $table.kode, builder: (column) => column);

  GeneratedColumn<int> get setor =>
      $composableBuilder(column: $table.setor, builder: (column) => column);

  GeneratedColumn<int> get ambil =>
      $composableBuilder(column: $table.ambil, builder: (column) => column);

  GeneratedColumn<int> get saldo =>
      $composableBuilder(column: $table.saldo, builder: (column) => column);
}

class $$BankTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BankTableTable,
          BankRow,
          $$BankTableTableFilterComposer,
          $$BankTableTableOrderingComposer,
          $$BankTableTableAnnotationComposer,
          $$BankTableTableCreateCompanionBuilder,
          $$BankTableTableUpdateCompanionBuilder,
          (BankRow, BaseReferences<_$AppDatabase, $BankTableTable, BankRow>),
          BankRow,
          PrefetchHooks Function()
        > {
  $$BankTableTableTableManager(_$AppDatabase db, $BankTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BankTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BankTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BankTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> no = const Value.absent(),
                Value<String> tanggal = const Value.absent(),
                Value<String> kode = const Value.absent(),
                Value<int> setor = const Value.absent(),
                Value<int> ambil = const Value.absent(),
                Value<int> saldo = const Value.absent(),
              }) => BankTableCompanion(
                no: no,
                tanggal: tanggal,
                kode: kode,
                setor: setor,
                ambil: ambil,
                saldo: saldo,
              ),
          createCompanionCallback:
              ({
                Value<int> no = const Value.absent(),
                required String tanggal,
                required String kode,
                Value<int> setor = const Value.absent(),
                Value<int> ambil = const Value.absent(),
                required int saldo,
              }) => BankTableCompanion.insert(
                no: no,
                tanggal: tanggal,
                kode: kode,
                setor: setor,
                ambil: ambil,
                saldo: saldo,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BankTableTable, BankRow>(table),
                  BaseReferences<_$AppDatabase, $BankTableTable, BankRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BankTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BankTableTable,
      BankRow,
      $$BankTableTableFilterComposer,
      $$BankTableTableOrderingComposer,
      $$BankTableTableAnnotationComposer,
      $$BankTableTableCreateCompanionBuilder,
      $$BankTableTableUpdateCompanionBuilder,
      (BankRow, BaseReferences<_$AppDatabase, $BankTableTable, BankRow>),
      BankRow,
      PrefetchHooks Function()
    >;
typedef $$PeminjamTableTableCreateCompanionBuilder =
    PeminjamTableCompanion Function({
      Value<int> nomor,
      required String nama,
      Value<String> jabatan,
      Value<String> alamat,
      Value<String> nohp,
      Value<int> total,
      Value<int> bayar,
      Value<int> sisa,
    });
typedef $$PeminjamTableTableUpdateCompanionBuilder =
    PeminjamTableCompanion Function({
      Value<int> nomor,
      Value<String> nama,
      Value<String> jabatan,
      Value<String> alamat,
      Value<String> nohp,
      Value<int> total,
      Value<int> bayar,
      Value<int> sisa,
    });

class $$PeminjamTableTableFilterComposer
    extends Composer<_$AppDatabase, $PeminjamTableTable> {
  $$PeminjamTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get nomor => $composableBuilder(
    column: $table.nomor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jabatan => $composableBuilder(
    column: $table.jabatan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alamat => $composableBuilder(
    column: $table.alamat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nohp => $composableBuilder(
    column: $table.nohp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bayar => $composableBuilder(
    column: $table.bayar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sisa => $composableBuilder(
    column: $table.sisa,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PeminjamTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PeminjamTableTable> {
  $$PeminjamTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get nomor => $composableBuilder(
    column: $table.nomor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jabatan => $composableBuilder(
    column: $table.jabatan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alamat => $composableBuilder(
    column: $table.alamat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nohp => $composableBuilder(
    column: $table.nohp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bayar => $composableBuilder(
    column: $table.bayar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sisa => $composableBuilder(
    column: $table.sisa,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PeminjamTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PeminjamTableTable> {
  $$PeminjamTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get nomor =>
      $composableBuilder(column: $table.nomor, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<String> get jabatan =>
      $composableBuilder(column: $table.jabatan, builder: (column) => column);

  GeneratedColumn<String> get alamat =>
      $composableBuilder(column: $table.alamat, builder: (column) => column);

  GeneratedColumn<String> get nohp =>
      $composableBuilder(column: $table.nohp, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<int> get bayar =>
      $composableBuilder(column: $table.bayar, builder: (column) => column);

  GeneratedColumn<int> get sisa =>
      $composableBuilder(column: $table.sisa, builder: (column) => column);
}

class $$PeminjamTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PeminjamTableTable,
          PeminjamRow,
          $$PeminjamTableTableFilterComposer,
          $$PeminjamTableTableOrderingComposer,
          $$PeminjamTableTableAnnotationComposer,
          $$PeminjamTableTableCreateCompanionBuilder,
          $$PeminjamTableTableUpdateCompanionBuilder,
          (
            PeminjamRow,
            BaseReferences<_$AppDatabase, $PeminjamTableTable, PeminjamRow>,
          ),
          PeminjamRow,
          PrefetchHooks Function()
        > {
  $$PeminjamTableTableTableManager(_$AppDatabase db, $PeminjamTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PeminjamTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PeminjamTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PeminjamTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> nomor = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<String> jabatan = const Value.absent(),
                Value<String> alamat = const Value.absent(),
                Value<String> nohp = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<int> bayar = const Value.absent(),
                Value<int> sisa = const Value.absent(),
              }) => PeminjamTableCompanion(
                nomor: nomor,
                nama: nama,
                jabatan: jabatan,
                alamat: alamat,
                nohp: nohp,
                total: total,
                bayar: bayar,
                sisa: sisa,
              ),
          createCompanionCallback:
              ({
                Value<int> nomor = const Value.absent(),
                required String nama,
                Value<String> jabatan = const Value.absent(),
                Value<String> alamat = const Value.absent(),
                Value<String> nohp = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<int> bayar = const Value.absent(),
                Value<int> sisa = const Value.absent(),
              }) => PeminjamTableCompanion.insert(
                nomor: nomor,
                nama: nama,
                jabatan: jabatan,
                alamat: alamat,
                nohp: nohp,
                total: total,
                bayar: bayar,
                sisa: sisa,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PeminjamTableTable, PeminjamRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PeminjamTableTable,
                    PeminjamRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PeminjamTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PeminjamTableTable,
      PeminjamRow,
      $$PeminjamTableTableFilterComposer,
      $$PeminjamTableTableOrderingComposer,
      $$PeminjamTableTableAnnotationComposer,
      $$PeminjamTableTableCreateCompanionBuilder,
      $$PeminjamTableTableUpdateCompanionBuilder,
      (
        PeminjamRow,
        BaseReferences<_$AppDatabase, $PeminjamTableTable, PeminjamRow>,
      ),
      PeminjamRow,
      PrefetchHooks Function()
    >;
typedef $$PinjamanTableTableCreateCompanionBuilder =
    PinjamanTableCompanion Function({
      required String no,
      required String tanggal,
      required int kodePeminjam,
      required int pinjaman,
      Value<int> setoran,
      required int sisa,
      Value<String> keterangan,
      Value<int> rowid,
    });
typedef $$PinjamanTableTableUpdateCompanionBuilder =
    PinjamanTableCompanion Function({
      Value<String> no,
      Value<String> tanggal,
      Value<int> kodePeminjam,
      Value<int> pinjaman,
      Value<int> setoran,
      Value<int> sisa,
      Value<String> keterangan,
      Value<int> rowid,
    });

class $$PinjamanTableTableFilterComposer
    extends Composer<_$AppDatabase, $PinjamanTableTable> {
  $$PinjamanTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get no => $composableBuilder(
    column: $table.no,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kodePeminjam => $composableBuilder(
    column: $table.kodePeminjam,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pinjaman => $composableBuilder(
    column: $table.pinjaman,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setoran => $composableBuilder(
    column: $table.setoran,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sisa => $composableBuilder(
    column: $table.sisa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PinjamanTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PinjamanTableTable> {
  $$PinjamanTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get no => $composableBuilder(
    column: $table.no,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kodePeminjam => $composableBuilder(
    column: $table.kodePeminjam,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pinjaman => $composableBuilder(
    column: $table.pinjaman,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setoran => $composableBuilder(
    column: $table.setoran,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sisa => $composableBuilder(
    column: $table.sisa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PinjamanTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PinjamanTableTable> {
  $$PinjamanTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get no =>
      $composableBuilder(column: $table.no, builder: (column) => column);

  GeneratedColumn<String> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<int> get kodePeminjam => $composableBuilder(
    column: $table.kodePeminjam,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pinjaman =>
      $composableBuilder(column: $table.pinjaman, builder: (column) => column);

  GeneratedColumn<int> get setoran =>
      $composableBuilder(column: $table.setoran, builder: (column) => column);

  GeneratedColumn<int> get sisa =>
      $composableBuilder(column: $table.sisa, builder: (column) => column);

  GeneratedColumn<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => column,
  );
}

class $$PinjamanTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PinjamanTableTable,
          PinjamanRow,
          $$PinjamanTableTableFilterComposer,
          $$PinjamanTableTableOrderingComposer,
          $$PinjamanTableTableAnnotationComposer,
          $$PinjamanTableTableCreateCompanionBuilder,
          $$PinjamanTableTableUpdateCompanionBuilder,
          (
            PinjamanRow,
            BaseReferences<_$AppDatabase, $PinjamanTableTable, PinjamanRow>,
          ),
          PinjamanRow,
          PrefetchHooks Function()
        > {
  $$PinjamanTableTableTableManager(_$AppDatabase db, $PinjamanTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PinjamanTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PinjamanTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PinjamanTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> no = const Value.absent(),
                Value<String> tanggal = const Value.absent(),
                Value<int> kodePeminjam = const Value.absent(),
                Value<int> pinjaman = const Value.absent(),
                Value<int> setoran = const Value.absent(),
                Value<int> sisa = const Value.absent(),
                Value<String> keterangan = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PinjamanTableCompanion(
                no: no,
                tanggal: tanggal,
                kodePeminjam: kodePeminjam,
                pinjaman: pinjaman,
                setoran: setoran,
                sisa: sisa,
                keterangan: keterangan,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String no,
                required String tanggal,
                required int kodePeminjam,
                required int pinjaman,
                Value<int> setoran = const Value.absent(),
                required int sisa,
                Value<String> keterangan = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PinjamanTableCompanion.insert(
                no: no,
                tanggal: tanggal,
                kodePeminjam: kodePeminjam,
                pinjaman: pinjaman,
                setoran: setoran,
                sisa: sisa,
                keterangan: keterangan,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PinjamanTableTable, PinjamanRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PinjamanTableTable,
                    PinjamanRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PinjamanTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PinjamanTableTable,
      PinjamanRow,
      $$PinjamanTableTableFilterComposer,
      $$PinjamanTableTableOrderingComposer,
      $$PinjamanTableTableAnnotationComposer,
      $$PinjamanTableTableCreateCompanionBuilder,
      $$PinjamanTableTableUpdateCompanionBuilder,
      (
        PinjamanRow,
        BaseReferences<_$AppDatabase, $PinjamanTableTable, PinjamanRow>,
      ),
      PinjamanRow,
      PrefetchHooks Function()
    >;
typedef $$PembayaranTableTableCreateCompanionBuilder =
    PembayaranTableCompanion Function({
      required String no,
      required String tanggal,
      required String noTrans,
      required int kode,
      required int pinjaman,
      required int setoran,
      required int sisa,
      required String keterangan,
      Value<int> rowid,
    });
typedef $$PembayaranTableTableUpdateCompanionBuilder =
    PembayaranTableCompanion Function({
      Value<String> no,
      Value<String> tanggal,
      Value<String> noTrans,
      Value<int> kode,
      Value<int> pinjaman,
      Value<int> setoran,
      Value<int> sisa,
      Value<String> keterangan,
      Value<int> rowid,
    });

class $$PembayaranTableTableFilterComposer
    extends Composer<_$AppDatabase, $PembayaranTableTable> {
  $$PembayaranTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get no => $composableBuilder(
    column: $table.no,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get noTrans => $composableBuilder(
    column: $table.noTrans,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kode => $composableBuilder(
    column: $table.kode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pinjaman => $composableBuilder(
    column: $table.pinjaman,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setoran => $composableBuilder(
    column: $table.setoran,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sisa => $composableBuilder(
    column: $table.sisa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PembayaranTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PembayaranTableTable> {
  $$PembayaranTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get no => $composableBuilder(
    column: $table.no,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get noTrans => $composableBuilder(
    column: $table.noTrans,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kode => $composableBuilder(
    column: $table.kode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pinjaman => $composableBuilder(
    column: $table.pinjaman,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setoran => $composableBuilder(
    column: $table.setoran,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sisa => $composableBuilder(
    column: $table.sisa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PembayaranTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PembayaranTableTable> {
  $$PembayaranTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get no =>
      $composableBuilder(column: $table.no, builder: (column) => column);

  GeneratedColumn<String> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<String> get noTrans =>
      $composableBuilder(column: $table.noTrans, builder: (column) => column);

  GeneratedColumn<int> get kode =>
      $composableBuilder(column: $table.kode, builder: (column) => column);

  GeneratedColumn<int> get pinjaman =>
      $composableBuilder(column: $table.pinjaman, builder: (column) => column);

  GeneratedColumn<int> get setoran =>
      $composableBuilder(column: $table.setoran, builder: (column) => column);

  GeneratedColumn<int> get sisa =>
      $composableBuilder(column: $table.sisa, builder: (column) => column);

  GeneratedColumn<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => column,
  );
}

class $$PembayaranTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PembayaranTableTable,
          PembayaranRow,
          $$PembayaranTableTableFilterComposer,
          $$PembayaranTableTableOrderingComposer,
          $$PembayaranTableTableAnnotationComposer,
          $$PembayaranTableTableCreateCompanionBuilder,
          $$PembayaranTableTableUpdateCompanionBuilder,
          (
            PembayaranRow,
            BaseReferences<_$AppDatabase, $PembayaranTableTable, PembayaranRow>,
          ),
          PembayaranRow,
          PrefetchHooks Function()
        > {
  $$PembayaranTableTableTableManager(
    _$AppDatabase db,
    $PembayaranTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PembayaranTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PembayaranTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PembayaranTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> no = const Value.absent(),
                Value<String> tanggal = const Value.absent(),
                Value<String> noTrans = const Value.absent(),
                Value<int> kode = const Value.absent(),
                Value<int> pinjaman = const Value.absent(),
                Value<int> setoran = const Value.absent(),
                Value<int> sisa = const Value.absent(),
                Value<String> keterangan = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PembayaranTableCompanion(
                no: no,
                tanggal: tanggal,
                noTrans: noTrans,
                kode: kode,
                pinjaman: pinjaman,
                setoran: setoran,
                sisa: sisa,
                keterangan: keterangan,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String no,
                required String tanggal,
                required String noTrans,
                required int kode,
                required int pinjaman,
                required int setoran,
                required int sisa,
                required String keterangan,
                Value<int> rowid = const Value.absent(),
              }) => PembayaranTableCompanion.insert(
                no: no,
                tanggal: tanggal,
                noTrans: noTrans,
                kode: kode,
                pinjaman: pinjaman,
                setoran: setoran,
                sisa: sisa,
                keterangan: keterangan,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PembayaranTableTable, PembayaranRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PembayaranTableTable,
                    PembayaranRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PembayaranTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PembayaranTableTable,
      PembayaranRow,
      $$PembayaranTableTableFilterComposer,
      $$PembayaranTableTableOrderingComposer,
      $$PembayaranTableTableAnnotationComposer,
      $$PembayaranTableTableCreateCompanionBuilder,
      $$PembayaranTableTableUpdateCompanionBuilder,
      (
        PembayaranRow,
        BaseReferences<_$AppDatabase, $PembayaranTableTable, PembayaranRow>,
      ),
      PembayaranRow,
      PrefetchHooks Function()
    >;
typedef $$SettingTableTableCreateCompanionBuilder =
    SettingTableCompanion Function({
      required String username,
      required String passwordHash,
      required String passwordSalt,
      Value<int> animasi,
      Value<String> bground,
      Value<String> alamat,
      Value<String> telpon,
      Value<String> instansi,
      Value<String> logo,
      Value<int> adm,
      Value<int?> bgColor,
      Value<int?> graMode,
      Value<int?> graColor,
      Value<int?> foreColor,
      Value<int?> formColor,
      Value<int?> tabWarna1,
      Value<int?> tabWarna2,
      Value<int?> tabHuruf,
      Value<String> skin,
      Value<int> rowid,
    });
typedef $$SettingTableTableUpdateCompanionBuilder =
    SettingTableCompanion Function({
      Value<String> username,
      Value<String> passwordHash,
      Value<String> passwordSalt,
      Value<int> animasi,
      Value<String> bground,
      Value<String> alamat,
      Value<String> telpon,
      Value<String> instansi,
      Value<String> logo,
      Value<int> adm,
      Value<int?> bgColor,
      Value<int?> graMode,
      Value<int?> graColor,
      Value<int?> foreColor,
      Value<int?> formColor,
      Value<int?> tabWarna1,
      Value<int?> tabWarna2,
      Value<int?> tabHuruf,
      Value<String> skin,
      Value<int> rowid,
    });

class $$SettingTableTableFilterComposer
    extends Composer<_$AppDatabase, $SettingTableTable> {
  $$SettingTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordSalt => $composableBuilder(
    column: $table.passwordSalt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get animasi => $composableBuilder(
    column: $table.animasi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bground => $composableBuilder(
    column: $table.bground,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alamat => $composableBuilder(
    column: $table.alamat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telpon => $composableBuilder(
    column: $table.telpon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instansi => $composableBuilder(
    column: $table.instansi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logo => $composableBuilder(
    column: $table.logo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get adm => $composableBuilder(
    column: $table.adm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bgColor => $composableBuilder(
    column: $table.bgColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get graMode => $composableBuilder(
    column: $table.graMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get graColor => $composableBuilder(
    column: $table.graColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get foreColor => $composableBuilder(
    column: $table.foreColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get formColor => $composableBuilder(
    column: $table.formColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tabWarna1 => $composableBuilder(
    column: $table.tabWarna1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tabWarna2 => $composableBuilder(
    column: $table.tabWarna2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tabHuruf => $composableBuilder(
    column: $table.tabHuruf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skin => $composableBuilder(
    column: $table.skin,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingTableTable> {
  $$SettingTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordSalt => $composableBuilder(
    column: $table.passwordSalt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get animasi => $composableBuilder(
    column: $table.animasi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bground => $composableBuilder(
    column: $table.bground,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alamat => $composableBuilder(
    column: $table.alamat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telpon => $composableBuilder(
    column: $table.telpon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instansi => $composableBuilder(
    column: $table.instansi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logo => $composableBuilder(
    column: $table.logo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get adm => $composableBuilder(
    column: $table.adm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bgColor => $composableBuilder(
    column: $table.bgColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get graMode => $composableBuilder(
    column: $table.graMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get graColor => $composableBuilder(
    column: $table.graColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get foreColor => $composableBuilder(
    column: $table.foreColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get formColor => $composableBuilder(
    column: $table.formColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tabWarna1 => $composableBuilder(
    column: $table.tabWarna1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tabWarna2 => $composableBuilder(
    column: $table.tabWarna2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tabHuruf => $composableBuilder(
    column: $table.tabHuruf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skin => $composableBuilder(
    column: $table.skin,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingTableTable> {
  $$SettingTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get passwordSalt => $composableBuilder(
    column: $table.passwordSalt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get animasi =>
      $composableBuilder(column: $table.animasi, builder: (column) => column);

  GeneratedColumn<String> get bground =>
      $composableBuilder(column: $table.bground, builder: (column) => column);

  GeneratedColumn<String> get alamat =>
      $composableBuilder(column: $table.alamat, builder: (column) => column);

  GeneratedColumn<String> get telpon =>
      $composableBuilder(column: $table.telpon, builder: (column) => column);

  GeneratedColumn<String> get instansi =>
      $composableBuilder(column: $table.instansi, builder: (column) => column);

  GeneratedColumn<String> get logo =>
      $composableBuilder(column: $table.logo, builder: (column) => column);

  GeneratedColumn<int> get adm =>
      $composableBuilder(column: $table.adm, builder: (column) => column);

  GeneratedColumn<int> get bgColor =>
      $composableBuilder(column: $table.bgColor, builder: (column) => column);

  GeneratedColumn<int> get graMode =>
      $composableBuilder(column: $table.graMode, builder: (column) => column);

  GeneratedColumn<int> get graColor =>
      $composableBuilder(column: $table.graColor, builder: (column) => column);

  GeneratedColumn<int> get foreColor =>
      $composableBuilder(column: $table.foreColor, builder: (column) => column);

  GeneratedColumn<int> get formColor =>
      $composableBuilder(column: $table.formColor, builder: (column) => column);

  GeneratedColumn<int> get tabWarna1 =>
      $composableBuilder(column: $table.tabWarna1, builder: (column) => column);

  GeneratedColumn<int> get tabWarna2 =>
      $composableBuilder(column: $table.tabWarna2, builder: (column) => column);

  GeneratedColumn<int> get tabHuruf =>
      $composableBuilder(column: $table.tabHuruf, builder: (column) => column);

  GeneratedColumn<String> get skin =>
      $composableBuilder(column: $table.skin, builder: (column) => column);
}

class $$SettingTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingTableTable,
          SettingRow,
          $$SettingTableTableFilterComposer,
          $$SettingTableTableOrderingComposer,
          $$SettingTableTableAnnotationComposer,
          $$SettingTableTableCreateCompanionBuilder,
          $$SettingTableTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $SettingTableTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingTableTableTableManager(_$AppDatabase db, $SettingTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> username = const Value.absent(),
                Value<String> passwordHash = const Value.absent(),
                Value<String> passwordSalt = const Value.absent(),
                Value<int> animasi = const Value.absent(),
                Value<String> bground = const Value.absent(),
                Value<String> alamat = const Value.absent(),
                Value<String> telpon = const Value.absent(),
                Value<String> instansi = const Value.absent(),
                Value<String> logo = const Value.absent(),
                Value<int> adm = const Value.absent(),
                Value<int?> bgColor = const Value.absent(),
                Value<int?> graMode = const Value.absent(),
                Value<int?> graColor = const Value.absent(),
                Value<int?> foreColor = const Value.absent(),
                Value<int?> formColor = const Value.absent(),
                Value<int?> tabWarna1 = const Value.absent(),
                Value<int?> tabWarna2 = const Value.absent(),
                Value<int?> tabHuruf = const Value.absent(),
                Value<String> skin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingTableCompanion(
                username: username,
                passwordHash: passwordHash,
                passwordSalt: passwordSalt,
                animasi: animasi,
                bground: bground,
                alamat: alamat,
                telpon: telpon,
                instansi: instansi,
                logo: logo,
                adm: adm,
                bgColor: bgColor,
                graMode: graMode,
                graColor: graColor,
                foreColor: foreColor,
                formColor: formColor,
                tabWarna1: tabWarna1,
                tabWarna2: tabWarna2,
                tabHuruf: tabHuruf,
                skin: skin,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String username,
                required String passwordHash,
                required String passwordSalt,
                Value<int> animasi = const Value.absent(),
                Value<String> bground = const Value.absent(),
                Value<String> alamat = const Value.absent(),
                Value<String> telpon = const Value.absent(),
                Value<String> instansi = const Value.absent(),
                Value<String> logo = const Value.absent(),
                Value<int> adm = const Value.absent(),
                Value<int?> bgColor = const Value.absent(),
                Value<int?> graMode = const Value.absent(),
                Value<int?> graColor = const Value.absent(),
                Value<int?> foreColor = const Value.absent(),
                Value<int?> formColor = const Value.absent(),
                Value<int?> tabWarna1 = const Value.absent(),
                Value<int?> tabWarna2 = const Value.absent(),
                Value<int?> tabHuruf = const Value.absent(),
                Value<String> skin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingTableCompanion.insert(
                username: username,
                passwordHash: passwordHash,
                passwordSalt: passwordSalt,
                animasi: animasi,
                bground: bground,
                alamat: alamat,
                telpon: telpon,
                instansi: instansi,
                logo: logo,
                adm: adm,
                bgColor: bgColor,
                graMode: graMode,
                graColor: graColor,
                foreColor: foreColor,
                formColor: formColor,
                tabWarna1: tabWarna1,
                tabWarna2: tabWarna2,
                tabHuruf: tabHuruf,
                skin: skin,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingTableTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $SettingTableTable, SettingRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingTableTable,
      SettingRow,
      $$SettingTableTableFilterComposer,
      $$SettingTableTableOrderingComposer,
      $$SettingTableTableAnnotationComposer,
      $$SettingTableTableCreateCompanionBuilder,
      $$SettingTableTableUpdateCompanionBuilder,
      (
        SettingRow,
        BaseReferences<_$AppDatabase, $SettingTableTable, SettingRow>,
      ),
      SettingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$KelasTableTableTableManager get kelasTable =>
      $$KelasTableTableTableManager(_db, _db.kelasTable);
  $$NasabahTableTableTableManager get nasabahTable =>
      $$NasabahTableTableTableManager(_db, _db.nasabahTable);
  $$TransaksiTableTableTableManager get transaksiTable =>
      $$TransaksiTableTableTableManager(_db, _db.transaksiTable);
  $$BankTableTableTableManager get bankTable =>
      $$BankTableTableTableManager(_db, _db.bankTable);
  $$PeminjamTableTableTableManager get peminjamTable =>
      $$PeminjamTableTableTableManager(_db, _db.peminjamTable);
  $$PinjamanTableTableTableManager get pinjamanTable =>
      $$PinjamanTableTableTableManager(_db, _db.pinjamanTable);
  $$PembayaranTableTableTableManager get pembayaranTable =>
      $$PembayaranTableTableTableManager(_db, _db.pembayaranTable);
  $$SettingTableTableTableManager get settingTable =>
      $$SettingTableTableTableManager(_db, _db.settingTable);
}

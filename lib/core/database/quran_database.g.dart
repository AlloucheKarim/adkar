// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quran_database.dart';

// ignore_for_file: type=lint
class $ChaptersTable extends Chapters with TableInfo<$ChaptersTable, Chapter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChaptersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameArabicMeta = const VerificationMeta(
    'nameArabic',
  );
  @override
  late final GeneratedColumn<String> nameArabic = GeneratedColumn<String>(
    'name_arabic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameSimpleMeta = const VerificationMeta(
    'nameSimple',
  );
  @override
  late final GeneratedColumn<String> nameSimple = GeneratedColumn<String>(
    'name_simple',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameComplexMeta = const VerificationMeta(
    'nameComplex',
  );
  @override
  late final GeneratedColumn<String> nameComplex = GeneratedColumn<String>(
    'name_complex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameFrenchMeta = const VerificationMeta(
    'nameFrench',
  );
  @override
  late final GeneratedColumn<String> nameFrench = GeneratedColumn<String>(
    'name_french',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revelationPlaceMeta = const VerificationMeta(
    'revelationPlace',
  );
  @override
  late final GeneratedColumn<String> revelationPlace = GeneratedColumn<String>(
    'revelation_place',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revelationOrderMeta = const VerificationMeta(
    'revelationOrder',
  );
  @override
  late final GeneratedColumn<int> revelationOrder = GeneratedColumn<int>(
    'revelation_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _versesCountMeta = const VerificationMeta(
    'versesCount',
  );
  @override
  late final GeneratedColumn<int> versesCount = GeneratedColumn<int>(
    'verses_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterOrderMeta = const VerificationMeta(
    'chapterOrder',
  );
  @override
  late final GeneratedColumn<int> chapterOrder = GeneratedColumn<int>(
    'chapter_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bismillahPreMeta = const VerificationMeta(
    'bismillahPre',
  );
  @override
  late final GeneratedColumn<bool> bismillahPre = GeneratedColumn<bool>(
    'bismillah_pre',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("bismillah_pre" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nameArabic,
    nameSimple,
    nameComplex,
    nameFrench,
    revelationPlace,
    revelationOrder,
    versesCount,
    chapterOrder,
    bismillahPre,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapters';
  @override
  VerificationContext validateIntegrity(
    Insertable<Chapter> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name_arabic')) {
      context.handle(
        _nameArabicMeta,
        nameArabic.isAcceptableOrUnknown(data['name_arabic']!, _nameArabicMeta),
      );
    } else if (isInserting) {
      context.missing(_nameArabicMeta);
    }
    if (data.containsKey('name_simple')) {
      context.handle(
        _nameSimpleMeta,
        nameSimple.isAcceptableOrUnknown(data['name_simple']!, _nameSimpleMeta),
      );
    } else if (isInserting) {
      context.missing(_nameSimpleMeta);
    }
    if (data.containsKey('name_complex')) {
      context.handle(
        _nameComplexMeta,
        nameComplex.isAcceptableOrUnknown(
          data['name_complex']!,
          _nameComplexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nameComplexMeta);
    }
    if (data.containsKey('name_french')) {
      context.handle(
        _nameFrenchMeta,
        nameFrench.isAcceptableOrUnknown(data['name_french']!, _nameFrenchMeta),
      );
    }
    if (data.containsKey('revelation_place')) {
      context.handle(
        _revelationPlaceMeta,
        revelationPlace.isAcceptableOrUnknown(
          data['revelation_place']!,
          _revelationPlaceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_revelationPlaceMeta);
    }
    if (data.containsKey('revelation_order')) {
      context.handle(
        _revelationOrderMeta,
        revelationOrder.isAcceptableOrUnknown(
          data['revelation_order']!,
          _revelationOrderMeta,
        ),
      );
    }
    if (data.containsKey('verses_count')) {
      context.handle(
        _versesCountMeta,
        versesCount.isAcceptableOrUnknown(
          data['verses_count']!,
          _versesCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_versesCountMeta);
    }
    if (data.containsKey('chapter_order')) {
      context.handle(
        _chapterOrderMeta,
        chapterOrder.isAcceptableOrUnknown(
          data['chapter_order']!,
          _chapterOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chapterOrderMeta);
    }
    if (data.containsKey('bismillah_pre')) {
      context.handle(
        _bismillahPreMeta,
        bismillahPre.isAcceptableOrUnknown(
          data['bismillah_pre']!,
          _bismillahPreMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Chapter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Chapter(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nameArabic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_arabic'],
      )!,
      nameSimple: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_simple'],
      )!,
      nameComplex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_complex'],
      )!,
      nameFrench: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_french'],
      ),
      revelationPlace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revelation_place'],
      )!,
      revelationOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revelation_order'],
      )!,
      versesCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}verses_count'],
      )!,
      chapterOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_order'],
      )!,
      bismillahPre: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}bismillah_pre'],
      )!,
    );
  }

  @override
  $ChaptersTable createAlias(String alias) {
    return $ChaptersTable(attachedDatabase, alias);
  }
}

class Chapter extends DataClass implements Insertable<Chapter> {
  final int id;
  final String nameArabic;
  final String nameSimple;
  final String nameComplex;
  final String? nameFrench;
  final String revelationPlace;
  final int revelationOrder;
  final int versesCount;
  final int chapterOrder;
  final bool bismillahPre;
  const Chapter({
    required this.id,
    required this.nameArabic,
    required this.nameSimple,
    required this.nameComplex,
    this.nameFrench,
    required this.revelationPlace,
    required this.revelationOrder,
    required this.versesCount,
    required this.chapterOrder,
    required this.bismillahPre,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name_arabic'] = Variable<String>(nameArabic);
    map['name_simple'] = Variable<String>(nameSimple);
    map['name_complex'] = Variable<String>(nameComplex);
    if (!nullToAbsent || nameFrench != null) {
      map['name_french'] = Variable<String>(nameFrench);
    }
    map['revelation_place'] = Variable<String>(revelationPlace);
    map['revelation_order'] = Variable<int>(revelationOrder);
    map['verses_count'] = Variable<int>(versesCount);
    map['chapter_order'] = Variable<int>(chapterOrder);
    map['bismillah_pre'] = Variable<bool>(bismillahPre);
    return map;
  }

  ChaptersCompanion toCompanion(bool nullToAbsent) {
    return ChaptersCompanion(
      id: Value(id),
      nameArabic: Value(nameArabic),
      nameSimple: Value(nameSimple),
      nameComplex: Value(nameComplex),
      nameFrench: nameFrench == null && nullToAbsent
          ? const Value.absent()
          : Value(nameFrench),
      revelationPlace: Value(revelationPlace),
      revelationOrder: Value(revelationOrder),
      versesCount: Value(versesCount),
      chapterOrder: Value(chapterOrder),
      bismillahPre: Value(bismillahPre),
    );
  }

  factory Chapter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Chapter(
      id: serializer.fromJson<int>(json['id']),
      nameArabic: serializer.fromJson<String>(json['nameArabic']),
      nameSimple: serializer.fromJson<String>(json['nameSimple']),
      nameComplex: serializer.fromJson<String>(json['nameComplex']),
      nameFrench: serializer.fromJson<String?>(json['nameFrench']),
      revelationPlace: serializer.fromJson<String>(json['revelationPlace']),
      revelationOrder: serializer.fromJson<int>(json['revelationOrder']),
      versesCount: serializer.fromJson<int>(json['versesCount']),
      chapterOrder: serializer.fromJson<int>(json['chapterOrder']),
      bismillahPre: serializer.fromJson<bool>(json['bismillahPre']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nameArabic': serializer.toJson<String>(nameArabic),
      'nameSimple': serializer.toJson<String>(nameSimple),
      'nameComplex': serializer.toJson<String>(nameComplex),
      'nameFrench': serializer.toJson<String?>(nameFrench),
      'revelationPlace': serializer.toJson<String>(revelationPlace),
      'revelationOrder': serializer.toJson<int>(revelationOrder),
      'versesCount': serializer.toJson<int>(versesCount),
      'chapterOrder': serializer.toJson<int>(chapterOrder),
      'bismillahPre': serializer.toJson<bool>(bismillahPre),
    };
  }

  Chapter copyWith({
    int? id,
    String? nameArabic,
    String? nameSimple,
    String? nameComplex,
    Value<String?> nameFrench = const Value.absent(),
    String? revelationPlace,
    int? revelationOrder,
    int? versesCount,
    int? chapterOrder,
    bool? bismillahPre,
  }) => Chapter(
    id: id ?? this.id,
    nameArabic: nameArabic ?? this.nameArabic,
    nameSimple: nameSimple ?? this.nameSimple,
    nameComplex: nameComplex ?? this.nameComplex,
    nameFrench: nameFrench.present ? nameFrench.value : this.nameFrench,
    revelationPlace: revelationPlace ?? this.revelationPlace,
    revelationOrder: revelationOrder ?? this.revelationOrder,
    versesCount: versesCount ?? this.versesCount,
    chapterOrder: chapterOrder ?? this.chapterOrder,
    bismillahPre: bismillahPre ?? this.bismillahPre,
  );
  Chapter copyWithCompanion(ChaptersCompanion data) {
    return Chapter(
      id: data.id.present ? data.id.value : this.id,
      nameArabic: data.nameArabic.present
          ? data.nameArabic.value
          : this.nameArabic,
      nameSimple: data.nameSimple.present
          ? data.nameSimple.value
          : this.nameSimple,
      nameComplex: data.nameComplex.present
          ? data.nameComplex.value
          : this.nameComplex,
      nameFrench: data.nameFrench.present
          ? data.nameFrench.value
          : this.nameFrench,
      revelationPlace: data.revelationPlace.present
          ? data.revelationPlace.value
          : this.revelationPlace,
      revelationOrder: data.revelationOrder.present
          ? data.revelationOrder.value
          : this.revelationOrder,
      versesCount: data.versesCount.present
          ? data.versesCount.value
          : this.versesCount,
      chapterOrder: data.chapterOrder.present
          ? data.chapterOrder.value
          : this.chapterOrder,
      bismillahPre: data.bismillahPre.present
          ? data.bismillahPre.value
          : this.bismillahPre,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Chapter(')
          ..write('id: $id, ')
          ..write('nameArabic: $nameArabic, ')
          ..write('nameSimple: $nameSimple, ')
          ..write('nameComplex: $nameComplex, ')
          ..write('nameFrench: $nameFrench, ')
          ..write('revelationPlace: $revelationPlace, ')
          ..write('revelationOrder: $revelationOrder, ')
          ..write('versesCount: $versesCount, ')
          ..write('chapterOrder: $chapterOrder, ')
          ..write('bismillahPre: $bismillahPre')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nameArabic,
    nameSimple,
    nameComplex,
    nameFrench,
    revelationPlace,
    revelationOrder,
    versesCount,
    chapterOrder,
    bismillahPre,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Chapter &&
          other.id == this.id &&
          other.nameArabic == this.nameArabic &&
          other.nameSimple == this.nameSimple &&
          other.nameComplex == this.nameComplex &&
          other.nameFrench == this.nameFrench &&
          other.revelationPlace == this.revelationPlace &&
          other.revelationOrder == this.revelationOrder &&
          other.versesCount == this.versesCount &&
          other.chapterOrder == this.chapterOrder &&
          other.bismillahPre == this.bismillahPre);
}

class ChaptersCompanion extends UpdateCompanion<Chapter> {
  final Value<int> id;
  final Value<String> nameArabic;
  final Value<String> nameSimple;
  final Value<String> nameComplex;
  final Value<String?> nameFrench;
  final Value<String> revelationPlace;
  final Value<int> revelationOrder;
  final Value<int> versesCount;
  final Value<int> chapterOrder;
  final Value<bool> bismillahPre;
  const ChaptersCompanion({
    this.id = const Value.absent(),
    this.nameArabic = const Value.absent(),
    this.nameSimple = const Value.absent(),
    this.nameComplex = const Value.absent(),
    this.nameFrench = const Value.absent(),
    this.revelationPlace = const Value.absent(),
    this.revelationOrder = const Value.absent(),
    this.versesCount = const Value.absent(),
    this.chapterOrder = const Value.absent(),
    this.bismillahPre = const Value.absent(),
  });
  ChaptersCompanion.insert({
    this.id = const Value.absent(),
    required String nameArabic,
    required String nameSimple,
    required String nameComplex,
    this.nameFrench = const Value.absent(),
    required String revelationPlace,
    this.revelationOrder = const Value.absent(),
    required int versesCount,
    required int chapterOrder,
    this.bismillahPre = const Value.absent(),
  }) : nameArabic = Value(nameArabic),
       nameSimple = Value(nameSimple),
       nameComplex = Value(nameComplex),
       revelationPlace = Value(revelationPlace),
       versesCount = Value(versesCount),
       chapterOrder = Value(chapterOrder);
  static Insertable<Chapter> custom({
    Expression<int>? id,
    Expression<String>? nameArabic,
    Expression<String>? nameSimple,
    Expression<String>? nameComplex,
    Expression<String>? nameFrench,
    Expression<String>? revelationPlace,
    Expression<int>? revelationOrder,
    Expression<int>? versesCount,
    Expression<int>? chapterOrder,
    Expression<bool>? bismillahPre,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nameArabic != null) 'name_arabic': nameArabic,
      if (nameSimple != null) 'name_simple': nameSimple,
      if (nameComplex != null) 'name_complex': nameComplex,
      if (nameFrench != null) 'name_french': nameFrench,
      if (revelationPlace != null) 'revelation_place': revelationPlace,
      if (revelationOrder != null) 'revelation_order': revelationOrder,
      if (versesCount != null) 'verses_count': versesCount,
      if (chapterOrder != null) 'chapter_order': chapterOrder,
      if (bismillahPre != null) 'bismillah_pre': bismillahPre,
    });
  }

  ChaptersCompanion copyWith({
    Value<int>? id,
    Value<String>? nameArabic,
    Value<String>? nameSimple,
    Value<String>? nameComplex,
    Value<String?>? nameFrench,
    Value<String>? revelationPlace,
    Value<int>? revelationOrder,
    Value<int>? versesCount,
    Value<int>? chapterOrder,
    Value<bool>? bismillahPre,
  }) {
    return ChaptersCompanion(
      id: id ?? this.id,
      nameArabic: nameArabic ?? this.nameArabic,
      nameSimple: nameSimple ?? this.nameSimple,
      nameComplex: nameComplex ?? this.nameComplex,
      nameFrench: nameFrench ?? this.nameFrench,
      revelationPlace: revelationPlace ?? this.revelationPlace,
      revelationOrder: revelationOrder ?? this.revelationOrder,
      versesCount: versesCount ?? this.versesCount,
      chapterOrder: chapterOrder ?? this.chapterOrder,
      bismillahPre: bismillahPre ?? this.bismillahPre,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nameArabic.present) {
      map['name_arabic'] = Variable<String>(nameArabic.value);
    }
    if (nameSimple.present) {
      map['name_simple'] = Variable<String>(nameSimple.value);
    }
    if (nameComplex.present) {
      map['name_complex'] = Variable<String>(nameComplex.value);
    }
    if (nameFrench.present) {
      map['name_french'] = Variable<String>(nameFrench.value);
    }
    if (revelationPlace.present) {
      map['revelation_place'] = Variable<String>(revelationPlace.value);
    }
    if (revelationOrder.present) {
      map['revelation_order'] = Variable<int>(revelationOrder.value);
    }
    if (versesCount.present) {
      map['verses_count'] = Variable<int>(versesCount.value);
    }
    if (chapterOrder.present) {
      map['chapter_order'] = Variable<int>(chapterOrder.value);
    }
    if (bismillahPre.present) {
      map['bismillah_pre'] = Variable<bool>(bismillahPre.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChaptersCompanion(')
          ..write('id: $id, ')
          ..write('nameArabic: $nameArabic, ')
          ..write('nameSimple: $nameSimple, ')
          ..write('nameComplex: $nameComplex, ')
          ..write('nameFrench: $nameFrench, ')
          ..write('revelationPlace: $revelationPlace, ')
          ..write('revelationOrder: $revelationOrder, ')
          ..write('versesCount: $versesCount, ')
          ..write('chapterOrder: $chapterOrder, ')
          ..write('bismillahPre: $bismillahPre')
          ..write(')'))
        .toString();
  }
}

class $VersesTable extends Verses with TableInfo<$VersesTable, Verse> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VersesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verseKeyMeta = const VerificationMeta(
    'verseKey',
  );
  @override
  late final GeneratedColumn<String> verseKey = GeneratedColumn<String>(
    'verse_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verseNumberMeta = const VerificationMeta(
    'verseNumber',
  );
  @override
  late final GeneratedColumn<int> verseNumber = GeneratedColumn<int>(
    'verse_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textUthmaniMeta = const VerificationMeta(
    'textUthmani',
  );
  @override
  late final GeneratedColumn<String> textUthmani = GeneratedColumn<String>(
    'text_uthmani',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textTajweedMeta = const VerificationMeta(
    'textTajweed',
  );
  @override
  late final GeneratedColumn<String> textTajweed = GeneratedColumn<String>(
    'text_tajweed',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _juzNumberMeta = const VerificationMeta(
    'juzNumber',
  );
  @override
  late final GeneratedColumn<int> juzNumber = GeneratedColumn<int>(
    'juz_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hizbNumberMeta = const VerificationMeta(
    'hizbNumber',
  );
  @override
  late final GeneratedColumn<int> hizbNumber = GeneratedColumn<int>(
    'hizb_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _rubElHizbNumberMeta = const VerificationMeta(
    'rubElHizbNumber',
  );
  @override
  late final GeneratedColumn<int> rubElHizbNumber = GeneratedColumn<int>(
    'rub_el_hizb_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pageNumberMeta = const VerificationMeta(
    'pageNumber',
  );
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
    'page_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _searchTextArMeta = const VerificationMeta(
    'searchTextAr',
  );
  @override
  late final GeneratedColumn<String> searchTextAr = GeneratedColumn<String>(
    'search_text_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    verseKey,
    chapterId,
    verseNumber,
    textUthmani,
    textTajweed,
    juzNumber,
    hizbNumber,
    rubElHizbNumber,
    pageNumber,
    searchTextAr,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'verses';
  @override
  VerificationContext validateIntegrity(
    Insertable<Verse> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('verse_key')) {
      context.handle(
        _verseKeyMeta,
        verseKey.isAcceptableOrUnknown(data['verse_key']!, _verseKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_verseKeyMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('verse_number')) {
      context.handle(
        _verseNumberMeta,
        verseNumber.isAcceptableOrUnknown(
          data['verse_number']!,
          _verseNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_verseNumberMeta);
    }
    if (data.containsKey('text_uthmani')) {
      context.handle(
        _textUthmaniMeta,
        textUthmani.isAcceptableOrUnknown(
          data['text_uthmani']!,
          _textUthmaniMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_textUthmaniMeta);
    }
    if (data.containsKey('text_tajweed')) {
      context.handle(
        _textTajweedMeta,
        textTajweed.isAcceptableOrUnknown(
          data['text_tajweed']!,
          _textTajweedMeta,
        ),
      );
    }
    if (data.containsKey('juz_number')) {
      context.handle(
        _juzNumberMeta,
        juzNumber.isAcceptableOrUnknown(data['juz_number']!, _juzNumberMeta),
      );
    }
    if (data.containsKey('hizb_number')) {
      context.handle(
        _hizbNumberMeta,
        hizbNumber.isAcceptableOrUnknown(data['hizb_number']!, _hizbNumberMeta),
      );
    }
    if (data.containsKey('rub_el_hizb_number')) {
      context.handle(
        _rubElHizbNumberMeta,
        rubElHizbNumber.isAcceptableOrUnknown(
          data['rub_el_hizb_number']!,
          _rubElHizbNumberMeta,
        ),
      );
    }
    if (data.containsKey('page_number')) {
      context.handle(
        _pageNumberMeta,
        pageNumber.isAcceptableOrUnknown(data['page_number']!, _pageNumberMeta),
      );
    }
    if (data.containsKey('search_text_ar')) {
      context.handle(
        _searchTextArMeta,
        searchTextAr.isAcceptableOrUnknown(
          data['search_text_ar']!,
          _searchTextArMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Verse map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Verse(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      verseKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verse_key'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_id'],
      )!,
      verseNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}verse_number'],
      )!,
      textUthmani: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_uthmani'],
      )!,
      textTajweed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_tajweed'],
      ),
      juzNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}juz_number'],
      )!,
      hizbNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hizb_number'],
      )!,
      rubElHizbNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rub_el_hizb_number'],
      )!,
      pageNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_number'],
      )!,
      searchTextAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_text_ar'],
      )!,
    );
  }

  @override
  $VersesTable createAlias(String alias) {
    return $VersesTable(attachedDatabase, alias);
  }
}

class Verse extends DataClass implements Insertable<Verse> {
  final int id;
  final String verseKey;
  final int chapterId;
  final int verseNumber;

  /// Texte Uthmani intégral (NE JAMAIS normaliser ni altérer).
  final String textUthmani;

  /// Texte Tajwid coloré officiel QF (`text_uthmani_tajweed`), nullable si non synchronisé.
  final String? textTajweed;
  final int juzNumber;
  final int hizbNumber;
  final int rubElHizbNumber;
  final int pageNumber;

  /// Colonne normalisée UNIQUEMENT utilisée pour les requêtes de recherche locales.
  final String searchTextAr;
  const Verse({
    required this.id,
    required this.verseKey,
    required this.chapterId,
    required this.verseNumber,
    required this.textUthmani,
    this.textTajweed,
    required this.juzNumber,
    required this.hizbNumber,
    required this.rubElHizbNumber,
    required this.pageNumber,
    required this.searchTextAr,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['verse_key'] = Variable<String>(verseKey);
    map['chapter_id'] = Variable<int>(chapterId);
    map['verse_number'] = Variable<int>(verseNumber);
    map['text_uthmani'] = Variable<String>(textUthmani);
    if (!nullToAbsent || textTajweed != null) {
      map['text_tajweed'] = Variable<String>(textTajweed);
    }
    map['juz_number'] = Variable<int>(juzNumber);
    map['hizb_number'] = Variable<int>(hizbNumber);
    map['rub_el_hizb_number'] = Variable<int>(rubElHizbNumber);
    map['page_number'] = Variable<int>(pageNumber);
    map['search_text_ar'] = Variable<String>(searchTextAr);
    return map;
  }

  VersesCompanion toCompanion(bool nullToAbsent) {
    return VersesCompanion(
      id: Value(id),
      verseKey: Value(verseKey),
      chapterId: Value(chapterId),
      verseNumber: Value(verseNumber),
      textUthmani: Value(textUthmani),
      textTajweed: textTajweed == null && nullToAbsent
          ? const Value.absent()
          : Value(textTajweed),
      juzNumber: Value(juzNumber),
      hizbNumber: Value(hizbNumber),
      rubElHizbNumber: Value(rubElHizbNumber),
      pageNumber: Value(pageNumber),
      searchTextAr: Value(searchTextAr),
    );
  }

  factory Verse.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Verse(
      id: serializer.fromJson<int>(json['id']),
      verseKey: serializer.fromJson<String>(json['verseKey']),
      chapterId: serializer.fromJson<int>(json['chapterId']),
      verseNumber: serializer.fromJson<int>(json['verseNumber']),
      textUthmani: serializer.fromJson<String>(json['textUthmani']),
      textTajweed: serializer.fromJson<String?>(json['textTajweed']),
      juzNumber: serializer.fromJson<int>(json['juzNumber']),
      hizbNumber: serializer.fromJson<int>(json['hizbNumber']),
      rubElHizbNumber: serializer.fromJson<int>(json['rubElHizbNumber']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      searchTextAr: serializer.fromJson<String>(json['searchTextAr']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'verseKey': serializer.toJson<String>(verseKey),
      'chapterId': serializer.toJson<int>(chapterId),
      'verseNumber': serializer.toJson<int>(verseNumber),
      'textUthmani': serializer.toJson<String>(textUthmani),
      'textTajweed': serializer.toJson<String?>(textTajweed),
      'juzNumber': serializer.toJson<int>(juzNumber),
      'hizbNumber': serializer.toJson<int>(hizbNumber),
      'rubElHizbNumber': serializer.toJson<int>(rubElHizbNumber),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'searchTextAr': serializer.toJson<String>(searchTextAr),
    };
  }

  Verse copyWith({
    int? id,
    String? verseKey,
    int? chapterId,
    int? verseNumber,
    String? textUthmani,
    Value<String?> textTajweed = const Value.absent(),
    int? juzNumber,
    int? hizbNumber,
    int? rubElHizbNumber,
    int? pageNumber,
    String? searchTextAr,
  }) => Verse(
    id: id ?? this.id,
    verseKey: verseKey ?? this.verseKey,
    chapterId: chapterId ?? this.chapterId,
    verseNumber: verseNumber ?? this.verseNumber,
    textUthmani: textUthmani ?? this.textUthmani,
    textTajweed: textTajweed.present ? textTajweed.value : this.textTajweed,
    juzNumber: juzNumber ?? this.juzNumber,
    hizbNumber: hizbNumber ?? this.hizbNumber,
    rubElHizbNumber: rubElHizbNumber ?? this.rubElHizbNumber,
    pageNumber: pageNumber ?? this.pageNumber,
    searchTextAr: searchTextAr ?? this.searchTextAr,
  );
  Verse copyWithCompanion(VersesCompanion data) {
    return Verse(
      id: data.id.present ? data.id.value : this.id,
      verseKey: data.verseKey.present ? data.verseKey.value : this.verseKey,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      verseNumber: data.verseNumber.present
          ? data.verseNumber.value
          : this.verseNumber,
      textUthmani: data.textUthmani.present
          ? data.textUthmani.value
          : this.textUthmani,
      textTajweed: data.textTajweed.present
          ? data.textTajweed.value
          : this.textTajweed,
      juzNumber: data.juzNumber.present ? data.juzNumber.value : this.juzNumber,
      hizbNumber: data.hizbNumber.present
          ? data.hizbNumber.value
          : this.hizbNumber,
      rubElHizbNumber: data.rubElHizbNumber.present
          ? data.rubElHizbNumber.value
          : this.rubElHizbNumber,
      pageNumber: data.pageNumber.present
          ? data.pageNumber.value
          : this.pageNumber,
      searchTextAr: data.searchTextAr.present
          ? data.searchTextAr.value
          : this.searchTextAr,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Verse(')
          ..write('id: $id, ')
          ..write('verseKey: $verseKey, ')
          ..write('chapterId: $chapterId, ')
          ..write('verseNumber: $verseNumber, ')
          ..write('textUthmani: $textUthmani, ')
          ..write('textTajweed: $textTajweed, ')
          ..write('juzNumber: $juzNumber, ')
          ..write('hizbNumber: $hizbNumber, ')
          ..write('rubElHizbNumber: $rubElHizbNumber, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('searchTextAr: $searchTextAr')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    verseKey,
    chapterId,
    verseNumber,
    textUthmani,
    textTajweed,
    juzNumber,
    hizbNumber,
    rubElHizbNumber,
    pageNumber,
    searchTextAr,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Verse &&
          other.id == this.id &&
          other.verseKey == this.verseKey &&
          other.chapterId == this.chapterId &&
          other.verseNumber == this.verseNumber &&
          other.textUthmani == this.textUthmani &&
          other.textTajweed == this.textTajweed &&
          other.juzNumber == this.juzNumber &&
          other.hizbNumber == this.hizbNumber &&
          other.rubElHizbNumber == this.rubElHizbNumber &&
          other.pageNumber == this.pageNumber &&
          other.searchTextAr == this.searchTextAr);
}

class VersesCompanion extends UpdateCompanion<Verse> {
  final Value<int> id;
  final Value<String> verseKey;
  final Value<int> chapterId;
  final Value<int> verseNumber;
  final Value<String> textUthmani;
  final Value<String?> textTajweed;
  final Value<int> juzNumber;
  final Value<int> hizbNumber;
  final Value<int> rubElHizbNumber;
  final Value<int> pageNumber;
  final Value<String> searchTextAr;
  const VersesCompanion({
    this.id = const Value.absent(),
    this.verseKey = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.verseNumber = const Value.absent(),
    this.textUthmani = const Value.absent(),
    this.textTajweed = const Value.absent(),
    this.juzNumber = const Value.absent(),
    this.hizbNumber = const Value.absent(),
    this.rubElHizbNumber = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.searchTextAr = const Value.absent(),
  });
  VersesCompanion.insert({
    this.id = const Value.absent(),
    required String verseKey,
    required int chapterId,
    required int verseNumber,
    required String textUthmani,
    this.textTajweed = const Value.absent(),
    this.juzNumber = const Value.absent(),
    this.hizbNumber = const Value.absent(),
    this.rubElHizbNumber = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.searchTextAr = const Value.absent(),
  }) : verseKey = Value(verseKey),
       chapterId = Value(chapterId),
       verseNumber = Value(verseNumber),
       textUthmani = Value(textUthmani);
  static Insertable<Verse> custom({
    Expression<int>? id,
    Expression<String>? verseKey,
    Expression<int>? chapterId,
    Expression<int>? verseNumber,
    Expression<String>? textUthmani,
    Expression<String>? textTajweed,
    Expression<int>? juzNumber,
    Expression<int>? hizbNumber,
    Expression<int>? rubElHizbNumber,
    Expression<int>? pageNumber,
    Expression<String>? searchTextAr,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (verseKey != null) 'verse_key': verseKey,
      if (chapterId != null) 'chapter_id': chapterId,
      if (verseNumber != null) 'verse_number': verseNumber,
      if (textUthmani != null) 'text_uthmani': textUthmani,
      if (textTajweed != null) 'text_tajweed': textTajweed,
      if (juzNumber != null) 'juz_number': juzNumber,
      if (hizbNumber != null) 'hizb_number': hizbNumber,
      if (rubElHizbNumber != null) 'rub_el_hizb_number': rubElHizbNumber,
      if (pageNumber != null) 'page_number': pageNumber,
      if (searchTextAr != null) 'search_text_ar': searchTextAr,
    });
  }

  VersesCompanion copyWith({
    Value<int>? id,
    Value<String>? verseKey,
    Value<int>? chapterId,
    Value<int>? verseNumber,
    Value<String>? textUthmani,
    Value<String?>? textTajweed,
    Value<int>? juzNumber,
    Value<int>? hizbNumber,
    Value<int>? rubElHizbNumber,
    Value<int>? pageNumber,
    Value<String>? searchTextAr,
  }) {
    return VersesCompanion(
      id: id ?? this.id,
      verseKey: verseKey ?? this.verseKey,
      chapterId: chapterId ?? this.chapterId,
      verseNumber: verseNumber ?? this.verseNumber,
      textUthmani: textUthmani ?? this.textUthmani,
      textTajweed: textTajweed ?? this.textTajweed,
      juzNumber: juzNumber ?? this.juzNumber,
      hizbNumber: hizbNumber ?? this.hizbNumber,
      rubElHizbNumber: rubElHizbNumber ?? this.rubElHizbNumber,
      pageNumber: pageNumber ?? this.pageNumber,
      searchTextAr: searchTextAr ?? this.searchTextAr,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (verseKey.present) {
      map['verse_key'] = Variable<String>(verseKey.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (verseNumber.present) {
      map['verse_number'] = Variable<int>(verseNumber.value);
    }
    if (textUthmani.present) {
      map['text_uthmani'] = Variable<String>(textUthmani.value);
    }
    if (textTajweed.present) {
      map['text_tajweed'] = Variable<String>(textTajweed.value);
    }
    if (juzNumber.present) {
      map['juz_number'] = Variable<int>(juzNumber.value);
    }
    if (hizbNumber.present) {
      map['hizb_number'] = Variable<int>(hizbNumber.value);
    }
    if (rubElHizbNumber.present) {
      map['rub_el_hizb_number'] = Variable<int>(rubElHizbNumber.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (searchTextAr.present) {
      map['search_text_ar'] = Variable<String>(searchTextAr.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VersesCompanion(')
          ..write('id: $id, ')
          ..write('verseKey: $verseKey, ')
          ..write('chapterId: $chapterId, ')
          ..write('verseNumber: $verseNumber, ')
          ..write('textUthmani: $textUthmani, ')
          ..write('textTajweed: $textTajweed, ')
          ..write('juzNumber: $juzNumber, ')
          ..write('hizbNumber: $hizbNumber, ')
          ..write('rubElHizbNumber: $rubElHizbNumber, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('searchTextAr: $searchTextAr')
          ..write(')'))
        .toString();
  }
}

class $TranslationsTable extends Translations
    with TableInfo<$TranslationsTable, Translation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _verseKeyMeta = const VerificationMeta(
    'verseKey',
  );
  @override
  late final GeneratedColumn<String> verseKey = GeneratedColumn<String>(
    'verse_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resourceIdMeta = const VerificationMeta(
    'resourceId',
  );
  @override
  late final GeneratedColumn<int> resourceId = GeneratedColumn<int>(
    'resource_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resourceNameMeta = const VerificationMeta(
    'resourceName',
  );
  @override
  late final GeneratedColumn<String> resourceName = GeneratedColumn<String>(
    'resource_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _searchTextMeta = const VerificationMeta(
    'searchText',
  );
  @override
  late final GeneratedColumn<String> searchText = GeneratedColumn<String>(
    'search_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    verseKey,
    resourceId,
    language,
    content,
    resourceName,
    searchText,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Translation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('verse_key')) {
      context.handle(
        _verseKeyMeta,
        verseKey.isAcceptableOrUnknown(data['verse_key']!, _verseKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_verseKeyMeta);
    }
    if (data.containsKey('resource_id')) {
      context.handle(
        _resourceIdMeta,
        resourceId.isAcceptableOrUnknown(data['resource_id']!, _resourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_resourceIdMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('resource_name')) {
      context.handle(
        _resourceNameMeta,
        resourceName.isAcceptableOrUnknown(
          data['resource_name']!,
          _resourceNameMeta,
        ),
      );
    }
    if (data.containsKey('search_text')) {
      context.handle(
        _searchTextMeta,
        searchText.isAcceptableOrUnknown(data['search_text']!, _searchTextMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {verseKey, resourceId},
  ];
  @override
  Translation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Translation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      verseKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verse_key'],
      )!,
      resourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resource_id'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      resourceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resource_name'],
      ),
      searchText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_text'],
      )!,
    );
  }

  @override
  $TranslationsTable createAlias(String alias) {
    return $TranslationsTable(attachedDatabase, alias);
  }
}

class Translation extends DataClass implements Insertable<Translation> {
  final int id;
  final String verseKey;
  final int resourceId;
  final String language;
  final String content;
  final String? resourceName;
  final String searchText;
  const Translation({
    required this.id,
    required this.verseKey,
    required this.resourceId,
    required this.language,
    required this.content,
    this.resourceName,
    required this.searchText,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['verse_key'] = Variable<String>(verseKey);
    map['resource_id'] = Variable<int>(resourceId);
    map['language'] = Variable<String>(language);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || resourceName != null) {
      map['resource_name'] = Variable<String>(resourceName);
    }
    map['search_text'] = Variable<String>(searchText);
    return map;
  }

  TranslationsCompanion toCompanion(bool nullToAbsent) {
    return TranslationsCompanion(
      id: Value(id),
      verseKey: Value(verseKey),
      resourceId: Value(resourceId),
      language: Value(language),
      content: Value(content),
      resourceName: resourceName == null && nullToAbsent
          ? const Value.absent()
          : Value(resourceName),
      searchText: Value(searchText),
    );
  }

  factory Translation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Translation(
      id: serializer.fromJson<int>(json['id']),
      verseKey: serializer.fromJson<String>(json['verseKey']),
      resourceId: serializer.fromJson<int>(json['resourceId']),
      language: serializer.fromJson<String>(json['language']),
      content: serializer.fromJson<String>(json['content']),
      resourceName: serializer.fromJson<String?>(json['resourceName']),
      searchText: serializer.fromJson<String>(json['searchText']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'verseKey': serializer.toJson<String>(verseKey),
      'resourceId': serializer.toJson<int>(resourceId),
      'language': serializer.toJson<String>(language),
      'content': serializer.toJson<String>(content),
      'resourceName': serializer.toJson<String?>(resourceName),
      'searchText': serializer.toJson<String>(searchText),
    };
  }

  Translation copyWith({
    int? id,
    String? verseKey,
    int? resourceId,
    String? language,
    String? content,
    Value<String?> resourceName = const Value.absent(),
    String? searchText,
  }) => Translation(
    id: id ?? this.id,
    verseKey: verseKey ?? this.verseKey,
    resourceId: resourceId ?? this.resourceId,
    language: language ?? this.language,
    content: content ?? this.content,
    resourceName: resourceName.present ? resourceName.value : this.resourceName,
    searchText: searchText ?? this.searchText,
  );
  Translation copyWithCompanion(TranslationsCompanion data) {
    return Translation(
      id: data.id.present ? data.id.value : this.id,
      verseKey: data.verseKey.present ? data.verseKey.value : this.verseKey,
      resourceId: data.resourceId.present
          ? data.resourceId.value
          : this.resourceId,
      language: data.language.present ? data.language.value : this.language,
      content: data.content.present ? data.content.value : this.content,
      resourceName: data.resourceName.present
          ? data.resourceName.value
          : this.resourceName,
      searchText: data.searchText.present
          ? data.searchText.value
          : this.searchText,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Translation(')
          ..write('id: $id, ')
          ..write('verseKey: $verseKey, ')
          ..write('resourceId: $resourceId, ')
          ..write('language: $language, ')
          ..write('content: $content, ')
          ..write('resourceName: $resourceName, ')
          ..write('searchText: $searchText')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    verseKey,
    resourceId,
    language,
    content,
    resourceName,
    searchText,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Translation &&
          other.id == this.id &&
          other.verseKey == this.verseKey &&
          other.resourceId == this.resourceId &&
          other.language == this.language &&
          other.content == this.content &&
          other.resourceName == this.resourceName &&
          other.searchText == this.searchText);
}

class TranslationsCompanion extends UpdateCompanion<Translation> {
  final Value<int> id;
  final Value<String> verseKey;
  final Value<int> resourceId;
  final Value<String> language;
  final Value<String> content;
  final Value<String?> resourceName;
  final Value<String> searchText;
  const TranslationsCompanion({
    this.id = const Value.absent(),
    this.verseKey = const Value.absent(),
    this.resourceId = const Value.absent(),
    this.language = const Value.absent(),
    this.content = const Value.absent(),
    this.resourceName = const Value.absent(),
    this.searchText = const Value.absent(),
  });
  TranslationsCompanion.insert({
    this.id = const Value.absent(),
    required String verseKey,
    required int resourceId,
    required String language,
    required String content,
    this.resourceName = const Value.absent(),
    this.searchText = const Value.absent(),
  }) : verseKey = Value(verseKey),
       resourceId = Value(resourceId),
       language = Value(language),
       content = Value(content);
  static Insertable<Translation> custom({
    Expression<int>? id,
    Expression<String>? verseKey,
    Expression<int>? resourceId,
    Expression<String>? language,
    Expression<String>? content,
    Expression<String>? resourceName,
    Expression<String>? searchText,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (verseKey != null) 'verse_key': verseKey,
      if (resourceId != null) 'resource_id': resourceId,
      if (language != null) 'language': language,
      if (content != null) 'content': content,
      if (resourceName != null) 'resource_name': resourceName,
      if (searchText != null) 'search_text': searchText,
    });
  }

  TranslationsCompanion copyWith({
    Value<int>? id,
    Value<String>? verseKey,
    Value<int>? resourceId,
    Value<String>? language,
    Value<String>? content,
    Value<String?>? resourceName,
    Value<String>? searchText,
  }) {
    return TranslationsCompanion(
      id: id ?? this.id,
      verseKey: verseKey ?? this.verseKey,
      resourceId: resourceId ?? this.resourceId,
      language: language ?? this.language,
      content: content ?? this.content,
      resourceName: resourceName ?? this.resourceName,
      searchText: searchText ?? this.searchText,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (verseKey.present) {
      map['verse_key'] = Variable<String>(verseKey.value);
    }
    if (resourceId.present) {
      map['resource_id'] = Variable<int>(resourceId.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (resourceName.present) {
      map['resource_name'] = Variable<String>(resourceName.value);
    }
    if (searchText.present) {
      map['search_text'] = Variable<String>(searchText.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TranslationsCompanion(')
          ..write('id: $id, ')
          ..write('verseKey: $verseKey, ')
          ..write('resourceId: $resourceId, ')
          ..write('language: $language, ')
          ..write('content: $content, ')
          ..write('resourceName: $resourceName, ')
          ..write('searchText: $searchText')
          ..write(')'))
        .toString();
  }
}

class $WordTranslationsTable extends WordTranslations
    with TableInfo<$WordTranslationsTable, WordTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordTranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _verseKeyMeta = const VerificationMeta(
    'verseKey',
  );
  @override
  late final GeneratedColumn<String> verseKey = GeneratedColumn<String>(
    'verse_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<int> wordId = GeneratedColumn<int>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resourceIdMeta = const VerificationMeta(
    'resourceId',
  );
  @override
  late final GeneratedColumn<int> resourceId = GeneratedColumn<int>(
    'resource_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textUthmaniMeta = const VerificationMeta(
    'textUthmani',
  );
  @override
  late final GeneratedColumn<String> textUthmani = GeneratedColumn<String>(
    'text_uthmani',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _translationTextMeta = const VerificationMeta(
    'translationText',
  );
  @override
  late final GeneratedColumn<String> translationText = GeneratedColumn<String>(
    'translation_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _transliterationMeta = const VerificationMeta(
    'transliteration',
  );
  @override
  late final GeneratedColumn<String> transliteration = GeneratedColumn<String>(
    'transliteration',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _charTypeNameMeta = const VerificationMeta(
    'charTypeName',
  );
  @override
  late final GeneratedColumn<String> charTypeName = GeneratedColumn<String>(
    'char_type_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('word'),
  );
  static const VerificationMeta _audioUrlMeta = const VerificationMeta(
    'audioUrl',
  );
  @override
  late final GeneratedColumn<String> audioUrl = GeneratedColumn<String>(
    'audio_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    verseKey,
    wordId,
    resourceId,
    position,
    textUthmani,
    translationText,
    transliteration,
    charTypeName,
    audioUrl,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('verse_key')) {
      context.handle(
        _verseKeyMeta,
        verseKey.isAcceptableOrUnknown(data['verse_key']!, _verseKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_verseKeyMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('resource_id')) {
      context.handle(
        _resourceIdMeta,
        resourceId.isAcceptableOrUnknown(data['resource_id']!, _resourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_resourceIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('text_uthmani')) {
      context.handle(
        _textUthmaniMeta,
        textUthmani.isAcceptableOrUnknown(
          data['text_uthmani']!,
          _textUthmaniMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_textUthmaniMeta);
    }
    if (data.containsKey('translation_text')) {
      context.handle(
        _translationTextMeta,
        translationText.isAcceptableOrUnknown(
          data['translation_text']!,
          _translationTextMeta,
        ),
      );
    }
    if (data.containsKey('transliteration')) {
      context.handle(
        _transliterationMeta,
        transliteration.isAcceptableOrUnknown(
          data['transliteration']!,
          _transliterationMeta,
        ),
      );
    }
    if (data.containsKey('char_type_name')) {
      context.handle(
        _charTypeNameMeta,
        charTypeName.isAcceptableOrUnknown(
          data['char_type_name']!,
          _charTypeNameMeta,
        ),
      );
    }
    if (data.containsKey('audio_url')) {
      context.handle(
        _audioUrlMeta,
        audioUrl.isAcceptableOrUnknown(data['audio_url']!, _audioUrlMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {verseKey, wordId, resourceId},
  ];
  @override
  WordTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordTranslation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      verseKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verse_key'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_id'],
      )!,
      resourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resource_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      textUthmani: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_uthmani'],
      )!,
      translationText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation_text'],
      ),
      transliteration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transliteration'],
      ),
      charTypeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}char_type_name'],
      )!,
      audioUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_url'],
      ),
    );
  }

  @override
  $WordTranslationsTable createAlias(String alias) {
    return $WordTranslationsTable(attachedDatabase, alias);
  }
}

class WordTranslation extends DataClass implements Insertable<WordTranslation> {
  final int id;
  final String verseKey;
  final int wordId;
  final int resourceId;
  final int position;
  final String textUthmani;
  final String? translationText;
  final String? transliteration;
  final String charTypeName;
  final String? audioUrl;
  const WordTranslation({
    required this.id,
    required this.verseKey,
    required this.wordId,
    required this.resourceId,
    required this.position,
    required this.textUthmani,
    this.translationText,
    this.transliteration,
    required this.charTypeName,
    this.audioUrl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['verse_key'] = Variable<String>(verseKey);
    map['word_id'] = Variable<int>(wordId);
    map['resource_id'] = Variable<int>(resourceId);
    map['position'] = Variable<int>(position);
    map['text_uthmani'] = Variable<String>(textUthmani);
    if (!nullToAbsent || translationText != null) {
      map['translation_text'] = Variable<String>(translationText);
    }
    if (!nullToAbsent || transliteration != null) {
      map['transliteration'] = Variable<String>(transliteration);
    }
    map['char_type_name'] = Variable<String>(charTypeName);
    if (!nullToAbsent || audioUrl != null) {
      map['audio_url'] = Variable<String>(audioUrl);
    }
    return map;
  }

  WordTranslationsCompanion toCompanion(bool nullToAbsent) {
    return WordTranslationsCompanion(
      id: Value(id),
      verseKey: Value(verseKey),
      wordId: Value(wordId),
      resourceId: Value(resourceId),
      position: Value(position),
      textUthmani: Value(textUthmani),
      translationText: translationText == null && nullToAbsent
          ? const Value.absent()
          : Value(translationText),
      transliteration: transliteration == null && nullToAbsent
          ? const Value.absent()
          : Value(transliteration),
      charTypeName: Value(charTypeName),
      audioUrl: audioUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(audioUrl),
    );
  }

  factory WordTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordTranslation(
      id: serializer.fromJson<int>(json['id']),
      verseKey: serializer.fromJson<String>(json['verseKey']),
      wordId: serializer.fromJson<int>(json['wordId']),
      resourceId: serializer.fromJson<int>(json['resourceId']),
      position: serializer.fromJson<int>(json['position']),
      textUthmani: serializer.fromJson<String>(json['textUthmani']),
      translationText: serializer.fromJson<String?>(json['translationText']),
      transliteration: serializer.fromJson<String?>(json['transliteration']),
      charTypeName: serializer.fromJson<String>(json['charTypeName']),
      audioUrl: serializer.fromJson<String?>(json['audioUrl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'verseKey': serializer.toJson<String>(verseKey),
      'wordId': serializer.toJson<int>(wordId),
      'resourceId': serializer.toJson<int>(resourceId),
      'position': serializer.toJson<int>(position),
      'textUthmani': serializer.toJson<String>(textUthmani),
      'translationText': serializer.toJson<String?>(translationText),
      'transliteration': serializer.toJson<String?>(transliteration),
      'charTypeName': serializer.toJson<String>(charTypeName),
      'audioUrl': serializer.toJson<String?>(audioUrl),
    };
  }

  WordTranslation copyWith({
    int? id,
    String? verseKey,
    int? wordId,
    int? resourceId,
    int? position,
    String? textUthmani,
    Value<String?> translationText = const Value.absent(),
    Value<String?> transliteration = const Value.absent(),
    String? charTypeName,
    Value<String?> audioUrl = const Value.absent(),
  }) => WordTranslation(
    id: id ?? this.id,
    verseKey: verseKey ?? this.verseKey,
    wordId: wordId ?? this.wordId,
    resourceId: resourceId ?? this.resourceId,
    position: position ?? this.position,
    textUthmani: textUthmani ?? this.textUthmani,
    translationText: translationText.present
        ? translationText.value
        : this.translationText,
    transliteration: transliteration.present
        ? transliteration.value
        : this.transliteration,
    charTypeName: charTypeName ?? this.charTypeName,
    audioUrl: audioUrl.present ? audioUrl.value : this.audioUrl,
  );
  WordTranslation copyWithCompanion(WordTranslationsCompanion data) {
    return WordTranslation(
      id: data.id.present ? data.id.value : this.id,
      verseKey: data.verseKey.present ? data.verseKey.value : this.verseKey,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      resourceId: data.resourceId.present
          ? data.resourceId.value
          : this.resourceId,
      position: data.position.present ? data.position.value : this.position,
      textUthmani: data.textUthmani.present
          ? data.textUthmani.value
          : this.textUthmani,
      translationText: data.translationText.present
          ? data.translationText.value
          : this.translationText,
      transliteration: data.transliteration.present
          ? data.transliteration.value
          : this.transliteration,
      charTypeName: data.charTypeName.present
          ? data.charTypeName.value
          : this.charTypeName,
      audioUrl: data.audioUrl.present ? data.audioUrl.value : this.audioUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordTranslation(')
          ..write('id: $id, ')
          ..write('verseKey: $verseKey, ')
          ..write('wordId: $wordId, ')
          ..write('resourceId: $resourceId, ')
          ..write('position: $position, ')
          ..write('textUthmani: $textUthmani, ')
          ..write('translationText: $translationText, ')
          ..write('transliteration: $transliteration, ')
          ..write('charTypeName: $charTypeName, ')
          ..write('audioUrl: $audioUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    verseKey,
    wordId,
    resourceId,
    position,
    textUthmani,
    translationText,
    transliteration,
    charTypeName,
    audioUrl,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordTranslation &&
          other.id == this.id &&
          other.verseKey == this.verseKey &&
          other.wordId == this.wordId &&
          other.resourceId == this.resourceId &&
          other.position == this.position &&
          other.textUthmani == this.textUthmani &&
          other.translationText == this.translationText &&
          other.transliteration == this.transliteration &&
          other.charTypeName == this.charTypeName &&
          other.audioUrl == this.audioUrl);
}

class WordTranslationsCompanion extends UpdateCompanion<WordTranslation> {
  final Value<int> id;
  final Value<String> verseKey;
  final Value<int> wordId;
  final Value<int> resourceId;
  final Value<int> position;
  final Value<String> textUthmani;
  final Value<String?> translationText;
  final Value<String?> transliteration;
  final Value<String> charTypeName;
  final Value<String?> audioUrl;
  const WordTranslationsCompanion({
    this.id = const Value.absent(),
    this.verseKey = const Value.absent(),
    this.wordId = const Value.absent(),
    this.resourceId = const Value.absent(),
    this.position = const Value.absent(),
    this.textUthmani = const Value.absent(),
    this.translationText = const Value.absent(),
    this.transliteration = const Value.absent(),
    this.charTypeName = const Value.absent(),
    this.audioUrl = const Value.absent(),
  });
  WordTranslationsCompanion.insert({
    this.id = const Value.absent(),
    required String verseKey,
    required int wordId,
    required int resourceId,
    required int position,
    required String textUthmani,
    this.translationText = const Value.absent(),
    this.transliteration = const Value.absent(),
    this.charTypeName = const Value.absent(),
    this.audioUrl = const Value.absent(),
  }) : verseKey = Value(verseKey),
       wordId = Value(wordId),
       resourceId = Value(resourceId),
       position = Value(position),
       textUthmani = Value(textUthmani);
  static Insertable<WordTranslation> custom({
    Expression<int>? id,
    Expression<String>? verseKey,
    Expression<int>? wordId,
    Expression<int>? resourceId,
    Expression<int>? position,
    Expression<String>? textUthmani,
    Expression<String>? translationText,
    Expression<String>? transliteration,
    Expression<String>? charTypeName,
    Expression<String>? audioUrl,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (verseKey != null) 'verse_key': verseKey,
      if (wordId != null) 'word_id': wordId,
      if (resourceId != null) 'resource_id': resourceId,
      if (position != null) 'position': position,
      if (textUthmani != null) 'text_uthmani': textUthmani,
      if (translationText != null) 'translation_text': translationText,
      if (transliteration != null) 'transliteration': transliteration,
      if (charTypeName != null) 'char_type_name': charTypeName,
      if (audioUrl != null) 'audio_url': audioUrl,
    });
  }

  WordTranslationsCompanion copyWith({
    Value<int>? id,
    Value<String>? verseKey,
    Value<int>? wordId,
    Value<int>? resourceId,
    Value<int>? position,
    Value<String>? textUthmani,
    Value<String?>? translationText,
    Value<String?>? transliteration,
    Value<String>? charTypeName,
    Value<String?>? audioUrl,
  }) {
    return WordTranslationsCompanion(
      id: id ?? this.id,
      verseKey: verseKey ?? this.verseKey,
      wordId: wordId ?? this.wordId,
      resourceId: resourceId ?? this.resourceId,
      position: position ?? this.position,
      textUthmani: textUthmani ?? this.textUthmani,
      translationText: translationText ?? this.translationText,
      transliteration: transliteration ?? this.transliteration,
      charTypeName: charTypeName ?? this.charTypeName,
      audioUrl: audioUrl ?? this.audioUrl,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (verseKey.present) {
      map['verse_key'] = Variable<String>(verseKey.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<int>(wordId.value);
    }
    if (resourceId.present) {
      map['resource_id'] = Variable<int>(resourceId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (textUthmani.present) {
      map['text_uthmani'] = Variable<String>(textUthmani.value);
    }
    if (translationText.present) {
      map['translation_text'] = Variable<String>(translationText.value);
    }
    if (transliteration.present) {
      map['transliteration'] = Variable<String>(transliteration.value);
    }
    if (charTypeName.present) {
      map['char_type_name'] = Variable<String>(charTypeName.value);
    }
    if (audioUrl.present) {
      map['audio_url'] = Variable<String>(audioUrl.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordTranslationsCompanion(')
          ..write('id: $id, ')
          ..write('verseKey: $verseKey, ')
          ..write('wordId: $wordId, ')
          ..write('resourceId: $resourceId, ')
          ..write('position: $position, ')
          ..write('textUthmani: $textUthmani, ')
          ..write('translationText: $translationText, ')
          ..write('transliteration: $transliteration, ')
          ..write('charTypeName: $charTypeName, ')
          ..write('audioUrl: $audioUrl')
          ..write(')'))
        .toString();
  }
}

class $TafsirsTable extends Tafsirs with TableInfo<$TafsirsTable, Tafsir> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TafsirsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _verseKeyMeta = const VerificationMeta(
    'verseKey',
  );
  @override
  late final GeneratedColumn<String> verseKey = GeneratedColumn<String>(
    'verse_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resourceIdMeta = const VerificationMeta(
    'resourceId',
  );
  @override
  late final GeneratedColumn<int> resourceId = GeneratedColumn<int>(
    'resource_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorNameMeta = const VerificationMeta(
    'authorName',
  );
  @override
  late final GeneratedColumn<String> authorName = GeneratedColumn<String>(
    'author_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resourceNameMeta = const VerificationMeta(
    'resourceName',
  );
  @override
  late final GeneratedColumn<String> resourceName = GeneratedColumn<String>(
    'resource_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    verseKey,
    resourceId,
    content,
    authorName,
    resourceName,
    language,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tafsirs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tafsir> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('verse_key')) {
      context.handle(
        _verseKeyMeta,
        verseKey.isAcceptableOrUnknown(data['verse_key']!, _verseKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_verseKeyMeta);
    }
    if (data.containsKey('resource_id')) {
      context.handle(
        _resourceIdMeta,
        resourceId.isAcceptableOrUnknown(data['resource_id']!, _resourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_resourceIdMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('author_name')) {
      context.handle(
        _authorNameMeta,
        authorName.isAcceptableOrUnknown(data['author_name']!, _authorNameMeta),
      );
    }
    if (data.containsKey('resource_name')) {
      context.handle(
        _resourceNameMeta,
        resourceName.isAcceptableOrUnknown(
          data['resource_name']!,
          _resourceNameMeta,
        ),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {verseKey, resourceId},
  ];
  @override
  Tafsir map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tafsir(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      verseKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verse_key'],
      )!,
      resourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resource_id'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      authorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_name'],
      ),
      resourceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resource_name'],
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
    );
  }

  @override
  $TafsirsTable createAlias(String alias) {
    return $TafsirsTable(attachedDatabase, alias);
  }
}

class Tafsir extends DataClass implements Insertable<Tafsir> {
  final int id;
  final String verseKey;
  final int resourceId;
  final String content;
  final String? authorName;
  final String? resourceName;
  final String language;
  const Tafsir({
    required this.id,
    required this.verseKey,
    required this.resourceId,
    required this.content,
    this.authorName,
    this.resourceName,
    required this.language,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['verse_key'] = Variable<String>(verseKey);
    map['resource_id'] = Variable<int>(resourceId);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || authorName != null) {
      map['author_name'] = Variable<String>(authorName);
    }
    if (!nullToAbsent || resourceName != null) {
      map['resource_name'] = Variable<String>(resourceName);
    }
    map['language'] = Variable<String>(language);
    return map;
  }

  TafsirsCompanion toCompanion(bool nullToAbsent) {
    return TafsirsCompanion(
      id: Value(id),
      verseKey: Value(verseKey),
      resourceId: Value(resourceId),
      content: Value(content),
      authorName: authorName == null && nullToAbsent
          ? const Value.absent()
          : Value(authorName),
      resourceName: resourceName == null && nullToAbsent
          ? const Value.absent()
          : Value(resourceName),
      language: Value(language),
    );
  }

  factory Tafsir.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tafsir(
      id: serializer.fromJson<int>(json['id']),
      verseKey: serializer.fromJson<String>(json['verseKey']),
      resourceId: serializer.fromJson<int>(json['resourceId']),
      content: serializer.fromJson<String>(json['content']),
      authorName: serializer.fromJson<String?>(json['authorName']),
      resourceName: serializer.fromJson<String?>(json['resourceName']),
      language: serializer.fromJson<String>(json['language']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'verseKey': serializer.toJson<String>(verseKey),
      'resourceId': serializer.toJson<int>(resourceId),
      'content': serializer.toJson<String>(content),
      'authorName': serializer.toJson<String?>(authorName),
      'resourceName': serializer.toJson<String?>(resourceName),
      'language': serializer.toJson<String>(language),
    };
  }

  Tafsir copyWith({
    int? id,
    String? verseKey,
    int? resourceId,
    String? content,
    Value<String?> authorName = const Value.absent(),
    Value<String?> resourceName = const Value.absent(),
    String? language,
  }) => Tafsir(
    id: id ?? this.id,
    verseKey: verseKey ?? this.verseKey,
    resourceId: resourceId ?? this.resourceId,
    content: content ?? this.content,
    authorName: authorName.present ? authorName.value : this.authorName,
    resourceName: resourceName.present ? resourceName.value : this.resourceName,
    language: language ?? this.language,
  );
  Tafsir copyWithCompanion(TafsirsCompanion data) {
    return Tafsir(
      id: data.id.present ? data.id.value : this.id,
      verseKey: data.verseKey.present ? data.verseKey.value : this.verseKey,
      resourceId: data.resourceId.present
          ? data.resourceId.value
          : this.resourceId,
      content: data.content.present ? data.content.value : this.content,
      authorName: data.authorName.present
          ? data.authorName.value
          : this.authorName,
      resourceName: data.resourceName.present
          ? data.resourceName.value
          : this.resourceName,
      language: data.language.present ? data.language.value : this.language,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tafsir(')
          ..write('id: $id, ')
          ..write('verseKey: $verseKey, ')
          ..write('resourceId: $resourceId, ')
          ..write('content: $content, ')
          ..write('authorName: $authorName, ')
          ..write('resourceName: $resourceName, ')
          ..write('language: $language')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    verseKey,
    resourceId,
    content,
    authorName,
    resourceName,
    language,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tafsir &&
          other.id == this.id &&
          other.verseKey == this.verseKey &&
          other.resourceId == this.resourceId &&
          other.content == this.content &&
          other.authorName == this.authorName &&
          other.resourceName == this.resourceName &&
          other.language == this.language);
}

class TafsirsCompanion extends UpdateCompanion<Tafsir> {
  final Value<int> id;
  final Value<String> verseKey;
  final Value<int> resourceId;
  final Value<String> content;
  final Value<String?> authorName;
  final Value<String?> resourceName;
  final Value<String> language;
  const TafsirsCompanion({
    this.id = const Value.absent(),
    this.verseKey = const Value.absent(),
    this.resourceId = const Value.absent(),
    this.content = const Value.absent(),
    this.authorName = const Value.absent(),
    this.resourceName = const Value.absent(),
    this.language = const Value.absent(),
  });
  TafsirsCompanion.insert({
    this.id = const Value.absent(),
    required String verseKey,
    required int resourceId,
    required String content,
    this.authorName = const Value.absent(),
    this.resourceName = const Value.absent(),
    required String language,
  }) : verseKey = Value(verseKey),
       resourceId = Value(resourceId),
       content = Value(content),
       language = Value(language);
  static Insertable<Tafsir> custom({
    Expression<int>? id,
    Expression<String>? verseKey,
    Expression<int>? resourceId,
    Expression<String>? content,
    Expression<String>? authorName,
    Expression<String>? resourceName,
    Expression<String>? language,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (verseKey != null) 'verse_key': verseKey,
      if (resourceId != null) 'resource_id': resourceId,
      if (content != null) 'content': content,
      if (authorName != null) 'author_name': authorName,
      if (resourceName != null) 'resource_name': resourceName,
      if (language != null) 'language': language,
    });
  }

  TafsirsCompanion copyWith({
    Value<int>? id,
    Value<String>? verseKey,
    Value<int>? resourceId,
    Value<String>? content,
    Value<String?>? authorName,
    Value<String?>? resourceName,
    Value<String>? language,
  }) {
    return TafsirsCompanion(
      id: id ?? this.id,
      verseKey: verseKey ?? this.verseKey,
      resourceId: resourceId ?? this.resourceId,
      content: content ?? this.content,
      authorName: authorName ?? this.authorName,
      resourceName: resourceName ?? this.resourceName,
      language: language ?? this.language,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (verseKey.present) {
      map['verse_key'] = Variable<String>(verseKey.value);
    }
    if (resourceId.present) {
      map['resource_id'] = Variable<int>(resourceId.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (authorName.present) {
      map['author_name'] = Variable<String>(authorName.value);
    }
    if (resourceName.present) {
      map['resource_name'] = Variable<String>(resourceName.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TafsirsCompanion(')
          ..write('id: $id, ')
          ..write('verseKey: $verseKey, ')
          ..write('resourceId: $resourceId, ')
          ..write('content: $content, ')
          ..write('authorName: $authorName, ')
          ..write('resourceName: $resourceName, ')
          ..write('language: $language')
          ..write(')'))
        .toString();
  }
}

class $RecitersTable extends Reciters with TableInfo<$RecitersTable, Reciter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecitersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recitationTypeMeta = const VerificationMeta(
    'recitationType',
  );
  @override
  late final GeneratedColumn<String> recitationType = GeneratedColumn<String>(
    'recitation_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _arabicNameMeta = const VerificationMeta(
    'arabicName',
  );
  @override
  late final GeneratedColumn<String> arabicName = GeneratedColumn<String>(
    'arabic_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _styleMeta = const VerificationMeta('style');
  @override
  late final GeneratedColumn<String> style = GeneratedColumn<String>(
    'style',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageNameMeta = const VerificationMeta(
    'languageName',
  );
  @override
  late final GeneratedColumn<String> languageName = GeneratedColumn<String>(
    'language_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    recitationType,
    name,
    arabicName,
    style,
    languageName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reciters';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reciter> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('recitation_type')) {
      context.handle(
        _recitationTypeMeta,
        recitationType.isAcceptableOrUnknown(
          data['recitation_type']!,
          _recitationTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recitationTypeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('arabic_name')) {
      context.handle(
        _arabicNameMeta,
        arabicName.isAcceptableOrUnknown(data['arabic_name']!, _arabicNameMeta),
      );
    }
    if (data.containsKey('style')) {
      context.handle(
        _styleMeta,
        style.isAcceptableOrUnknown(data['style']!, _styleMeta),
      );
    }
    if (data.containsKey('language_name')) {
      context.handle(
        _languageNameMeta,
        languageName.isAcceptableOrUnknown(
          data['language_name']!,
          _languageNameMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id, recitationType};
  @override
  Reciter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reciter(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      recitationType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recitation_type'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      arabicName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}arabic_name'],
      ),
      style: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}style'],
      ),
      languageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_name'],
      ),
    );
  }

  @override
  $RecitersTable createAlias(String alias) {
    return $RecitersTable(attachedDatabase, alias);
  }
}

class Reciter extends DataClass implements Insertable<Reciter> {
  final int id;
  final String recitationType;
  final String name;
  final String? arabicName;
  final String? style;
  final String? languageName;
  const Reciter({
    required this.id,
    required this.recitationType,
    required this.name,
    this.arabicName,
    this.style,
    this.languageName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['recitation_type'] = Variable<String>(recitationType);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || arabicName != null) {
      map['arabic_name'] = Variable<String>(arabicName);
    }
    if (!nullToAbsent || style != null) {
      map['style'] = Variable<String>(style);
    }
    if (!nullToAbsent || languageName != null) {
      map['language_name'] = Variable<String>(languageName);
    }
    return map;
  }

  RecitersCompanion toCompanion(bool nullToAbsent) {
    return RecitersCompanion(
      id: Value(id),
      recitationType: Value(recitationType),
      name: Value(name),
      arabicName: arabicName == null && nullToAbsent
          ? const Value.absent()
          : Value(arabicName),
      style: style == null && nullToAbsent
          ? const Value.absent()
          : Value(style),
      languageName: languageName == null && nullToAbsent
          ? const Value.absent()
          : Value(languageName),
    );
  }

  factory Reciter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reciter(
      id: serializer.fromJson<int>(json['id']),
      recitationType: serializer.fromJson<String>(json['recitationType']),
      name: serializer.fromJson<String>(json['name']),
      arabicName: serializer.fromJson<String?>(json['arabicName']),
      style: serializer.fromJson<String?>(json['style']),
      languageName: serializer.fromJson<String?>(json['languageName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'recitationType': serializer.toJson<String>(recitationType),
      'name': serializer.toJson<String>(name),
      'arabicName': serializer.toJson<String?>(arabicName),
      'style': serializer.toJson<String?>(style),
      'languageName': serializer.toJson<String?>(languageName),
    };
  }

  Reciter copyWith({
    int? id,
    String? recitationType,
    String? name,
    Value<String?> arabicName = const Value.absent(),
    Value<String?> style = const Value.absent(),
    Value<String?> languageName = const Value.absent(),
  }) => Reciter(
    id: id ?? this.id,
    recitationType: recitationType ?? this.recitationType,
    name: name ?? this.name,
    arabicName: arabicName.present ? arabicName.value : this.arabicName,
    style: style.present ? style.value : this.style,
    languageName: languageName.present ? languageName.value : this.languageName,
  );
  Reciter copyWithCompanion(RecitersCompanion data) {
    return Reciter(
      id: data.id.present ? data.id.value : this.id,
      recitationType: data.recitationType.present
          ? data.recitationType.value
          : this.recitationType,
      name: data.name.present ? data.name.value : this.name,
      arabicName: data.arabicName.present
          ? data.arabicName.value
          : this.arabicName,
      style: data.style.present ? data.style.value : this.style,
      languageName: data.languageName.present
          ? data.languageName.value
          : this.languageName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reciter(')
          ..write('id: $id, ')
          ..write('recitationType: $recitationType, ')
          ..write('name: $name, ')
          ..write('arabicName: $arabicName, ')
          ..write('style: $style, ')
          ..write('languageName: $languageName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, recitationType, name, arabicName, style, languageName);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reciter &&
          other.id == this.id &&
          other.recitationType == this.recitationType &&
          other.name == this.name &&
          other.arabicName == this.arabicName &&
          other.style == this.style &&
          other.languageName == this.languageName);
}

class RecitersCompanion extends UpdateCompanion<Reciter> {
  final Value<int> id;
  final Value<String> recitationType;
  final Value<String> name;
  final Value<String?> arabicName;
  final Value<String?> style;
  final Value<String?> languageName;
  final Value<int> rowid;
  const RecitersCompanion({
    this.id = const Value.absent(),
    this.recitationType = const Value.absent(),
    this.name = const Value.absent(),
    this.arabicName = const Value.absent(),
    this.style = const Value.absent(),
    this.languageName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecitersCompanion.insert({
    required int id,
    required String recitationType,
    required String name,
    this.arabicName = const Value.absent(),
    this.style = const Value.absent(),
    this.languageName = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       recitationType = Value(recitationType),
       name = Value(name);
  static Insertable<Reciter> custom({
    Expression<int>? id,
    Expression<String>? recitationType,
    Expression<String>? name,
    Expression<String>? arabicName,
    Expression<String>? style,
    Expression<String>? languageName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recitationType != null) 'recitation_type': recitationType,
      if (name != null) 'name': name,
      if (arabicName != null) 'arabic_name': arabicName,
      if (style != null) 'style': style,
      if (languageName != null) 'language_name': languageName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecitersCompanion copyWith({
    Value<int>? id,
    Value<String>? recitationType,
    Value<String>? name,
    Value<String?>? arabicName,
    Value<String?>? style,
    Value<String?>? languageName,
    Value<int>? rowid,
  }) {
    return RecitersCompanion(
      id: id ?? this.id,
      recitationType: recitationType ?? this.recitationType,
      name: name ?? this.name,
      arabicName: arabicName ?? this.arabicName,
      style: style ?? this.style,
      languageName: languageName ?? this.languageName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (recitationType.present) {
      map['recitation_type'] = Variable<String>(recitationType.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (arabicName.present) {
      map['arabic_name'] = Variable<String>(arabicName.value);
    }
    if (style.present) {
      map['style'] = Variable<String>(style.value);
    }
    if (languageName.present) {
      map['language_name'] = Variable<String>(languageName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecitersCompanion(')
          ..write('id: $id, ')
          ..write('recitationType: $recitationType, ')
          ..write('name: $name, ')
          ..write('arabicName: $arabicName, ')
          ..write('style: $style, ')
          ..write('languageName: $languageName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecitationsTable extends Recitations
    with TableInfo<$RecitationsTable, Recitation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecitationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _reciterIdMeta = const VerificationMeta(
    'reciterId',
  );
  @override
  late final GeneratedColumn<int> reciterId = GeneratedColumn<int>(
    'reciter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verseKeyMeta = const VerificationMeta(
    'verseKey',
  );
  @override
  late final GeneratedColumn<String> verseKey = GeneratedColumn<String>(
    'verse_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _audioUrlMeta = const VerificationMeta(
    'audioUrl',
  );
  @override
  late final GeneratedColumn<String> audioUrl = GeneratedColumn<String>(
    'audio_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isChapterLevelMeta = const VerificationMeta(
    'isChapterLevel',
  );
  @override
  late final GeneratedColumn<bool> isChapterLevel = GeneratedColumn<bool>(
    'is_chapter_level',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_chapter_level" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _segmentsJsonMeta = const VerificationMeta(
    'segmentsJson',
  );
  @override
  late final GeneratedColumn<String> segmentsJson = GeneratedColumn<String>(
    'segments_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    reciterId,
    chapterId,
    verseKey,
    audioUrl,
    durationMs,
    isChapterLevel,
    segmentsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recitations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recitation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('reciter_id')) {
      context.handle(
        _reciterIdMeta,
        reciterId.isAcceptableOrUnknown(data['reciter_id']!, _reciterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reciterIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('verse_key')) {
      context.handle(
        _verseKeyMeta,
        verseKey.isAcceptableOrUnknown(data['verse_key']!, _verseKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_verseKeyMeta);
    }
    if (data.containsKey('audio_url')) {
      context.handle(
        _audioUrlMeta,
        audioUrl.isAcceptableOrUnknown(data['audio_url']!, _audioUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_audioUrlMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('is_chapter_level')) {
      context.handle(
        _isChapterLevelMeta,
        isChapterLevel.isAcceptableOrUnknown(
          data['is_chapter_level']!,
          _isChapterLevelMeta,
        ),
      );
    }
    if (data.containsKey('segments_json')) {
      context.handle(
        _segmentsJsonMeta,
        segmentsJson.isAcceptableOrUnknown(
          data['segments_json']!,
          _segmentsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {reciterId, verseKey, isChapterLevel},
  ];
  @override
  Recitation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recitation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      reciterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reciter_id'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_id'],
      )!,
      verseKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verse_key'],
      )!,
      audioUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_url'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      isChapterLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_chapter_level'],
      )!,
      segmentsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}segments_json'],
      ),
    );
  }

  @override
  $RecitationsTable createAlias(String alias) {
    return $RecitationsTable(attachedDatabase, alias);
  }
}

class Recitation extends DataClass implements Insertable<Recitation> {
  final int id;
  final int reciterId;
  final int chapterId;
  final String verseKey;
  final String audioUrl;
  final int durationMs;
  final bool isChapterLevel;
  final String? segmentsJson;
  const Recitation({
    required this.id,
    required this.reciterId,
    required this.chapterId,
    required this.verseKey,
    required this.audioUrl,
    required this.durationMs,
    required this.isChapterLevel,
    this.segmentsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['reciter_id'] = Variable<int>(reciterId);
    map['chapter_id'] = Variable<int>(chapterId);
    map['verse_key'] = Variable<String>(verseKey);
    map['audio_url'] = Variable<String>(audioUrl);
    map['duration_ms'] = Variable<int>(durationMs);
    map['is_chapter_level'] = Variable<bool>(isChapterLevel);
    if (!nullToAbsent || segmentsJson != null) {
      map['segments_json'] = Variable<String>(segmentsJson);
    }
    return map;
  }

  RecitationsCompanion toCompanion(bool nullToAbsent) {
    return RecitationsCompanion(
      id: Value(id),
      reciterId: Value(reciterId),
      chapterId: Value(chapterId),
      verseKey: Value(verseKey),
      audioUrl: Value(audioUrl),
      durationMs: Value(durationMs),
      isChapterLevel: Value(isChapterLevel),
      segmentsJson: segmentsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(segmentsJson),
    );
  }

  factory Recitation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recitation(
      id: serializer.fromJson<int>(json['id']),
      reciterId: serializer.fromJson<int>(json['reciterId']),
      chapterId: serializer.fromJson<int>(json['chapterId']),
      verseKey: serializer.fromJson<String>(json['verseKey']),
      audioUrl: serializer.fromJson<String>(json['audioUrl']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      isChapterLevel: serializer.fromJson<bool>(json['isChapterLevel']),
      segmentsJson: serializer.fromJson<String?>(json['segmentsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'reciterId': serializer.toJson<int>(reciterId),
      'chapterId': serializer.toJson<int>(chapterId),
      'verseKey': serializer.toJson<String>(verseKey),
      'audioUrl': serializer.toJson<String>(audioUrl),
      'durationMs': serializer.toJson<int>(durationMs),
      'isChapterLevel': serializer.toJson<bool>(isChapterLevel),
      'segmentsJson': serializer.toJson<String?>(segmentsJson),
    };
  }

  Recitation copyWith({
    int? id,
    int? reciterId,
    int? chapterId,
    String? verseKey,
    String? audioUrl,
    int? durationMs,
    bool? isChapterLevel,
    Value<String?> segmentsJson = const Value.absent(),
  }) => Recitation(
    id: id ?? this.id,
    reciterId: reciterId ?? this.reciterId,
    chapterId: chapterId ?? this.chapterId,
    verseKey: verseKey ?? this.verseKey,
    audioUrl: audioUrl ?? this.audioUrl,
    durationMs: durationMs ?? this.durationMs,
    isChapterLevel: isChapterLevel ?? this.isChapterLevel,
    segmentsJson: segmentsJson.present ? segmentsJson.value : this.segmentsJson,
  );
  Recitation copyWithCompanion(RecitationsCompanion data) {
    return Recitation(
      id: data.id.present ? data.id.value : this.id,
      reciterId: data.reciterId.present ? data.reciterId.value : this.reciterId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      verseKey: data.verseKey.present ? data.verseKey.value : this.verseKey,
      audioUrl: data.audioUrl.present ? data.audioUrl.value : this.audioUrl,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      isChapterLevel: data.isChapterLevel.present
          ? data.isChapterLevel.value
          : this.isChapterLevel,
      segmentsJson: data.segmentsJson.present
          ? data.segmentsJson.value
          : this.segmentsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recitation(')
          ..write('id: $id, ')
          ..write('reciterId: $reciterId, ')
          ..write('chapterId: $chapterId, ')
          ..write('verseKey: $verseKey, ')
          ..write('audioUrl: $audioUrl, ')
          ..write('durationMs: $durationMs, ')
          ..write('isChapterLevel: $isChapterLevel, ')
          ..write('segmentsJson: $segmentsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    reciterId,
    chapterId,
    verseKey,
    audioUrl,
    durationMs,
    isChapterLevel,
    segmentsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recitation &&
          other.id == this.id &&
          other.reciterId == this.reciterId &&
          other.chapterId == this.chapterId &&
          other.verseKey == this.verseKey &&
          other.audioUrl == this.audioUrl &&
          other.durationMs == this.durationMs &&
          other.isChapterLevel == this.isChapterLevel &&
          other.segmentsJson == this.segmentsJson);
}

class RecitationsCompanion extends UpdateCompanion<Recitation> {
  final Value<int> id;
  final Value<int> reciterId;
  final Value<int> chapterId;
  final Value<String> verseKey;
  final Value<String> audioUrl;
  final Value<int> durationMs;
  final Value<bool> isChapterLevel;
  final Value<String?> segmentsJson;
  const RecitationsCompanion({
    this.id = const Value.absent(),
    this.reciterId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.verseKey = const Value.absent(),
    this.audioUrl = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.isChapterLevel = const Value.absent(),
    this.segmentsJson = const Value.absent(),
  });
  RecitationsCompanion.insert({
    this.id = const Value.absent(),
    required int reciterId,
    required int chapterId,
    required String verseKey,
    required String audioUrl,
    this.durationMs = const Value.absent(),
    this.isChapterLevel = const Value.absent(),
    this.segmentsJson = const Value.absent(),
  }) : reciterId = Value(reciterId),
       chapterId = Value(chapterId),
       verseKey = Value(verseKey),
       audioUrl = Value(audioUrl);
  static Insertable<Recitation> custom({
    Expression<int>? id,
    Expression<int>? reciterId,
    Expression<int>? chapterId,
    Expression<String>? verseKey,
    Expression<String>? audioUrl,
    Expression<int>? durationMs,
    Expression<bool>? isChapterLevel,
    Expression<String>? segmentsJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (reciterId != null) 'reciter_id': reciterId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (verseKey != null) 'verse_key': verseKey,
      if (audioUrl != null) 'audio_url': audioUrl,
      if (durationMs != null) 'duration_ms': durationMs,
      if (isChapterLevel != null) 'is_chapter_level': isChapterLevel,
      if (segmentsJson != null) 'segments_json': segmentsJson,
    });
  }

  RecitationsCompanion copyWith({
    Value<int>? id,
    Value<int>? reciterId,
    Value<int>? chapterId,
    Value<String>? verseKey,
    Value<String>? audioUrl,
    Value<int>? durationMs,
    Value<bool>? isChapterLevel,
    Value<String?>? segmentsJson,
  }) {
    return RecitationsCompanion(
      id: id ?? this.id,
      reciterId: reciterId ?? this.reciterId,
      chapterId: chapterId ?? this.chapterId,
      verseKey: verseKey ?? this.verseKey,
      audioUrl: audioUrl ?? this.audioUrl,
      durationMs: durationMs ?? this.durationMs,
      isChapterLevel: isChapterLevel ?? this.isChapterLevel,
      segmentsJson: segmentsJson ?? this.segmentsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (reciterId.present) {
      map['reciter_id'] = Variable<int>(reciterId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (verseKey.present) {
      map['verse_key'] = Variable<String>(verseKey.value);
    }
    if (audioUrl.present) {
      map['audio_url'] = Variable<String>(audioUrl.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (isChapterLevel.present) {
      map['is_chapter_level'] = Variable<bool>(isChapterLevel.value);
    }
    if (segmentsJson.present) {
      map['segments_json'] = Variable<String>(segmentsJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecitationsCompanion(')
          ..write('id: $id, ')
          ..write('reciterId: $reciterId, ')
          ..write('chapterId: $chapterId, ')
          ..write('verseKey: $verseKey, ')
          ..write('audioUrl: $audioUrl, ')
          ..write('durationMs: $durationMs, ')
          ..write('isChapterLevel: $isChapterLevel, ')
          ..write('segmentsJson: $segmentsJson')
          ..write(')'))
        .toString();
  }
}

class $BookmarksTable extends Bookmarks
    with TableInfo<$BookmarksTable, Bookmark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _verseKeyMeta = const VerificationMeta(
    'verseKey',
  );
  @override
  late final GeneratedColumn<String> verseKey = GeneratedColumn<String>(
    'verse_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _highlightColorMeta = const VerificationMeta(
    'highlightColor',
  );
  @override
  late final GeneratedColumn<int> highlightColor = GeneratedColumn<int>(
    'highlight_color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    verseKey,
    createdAt,
    note,
    highlightColor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bookmark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('verse_key')) {
      context.handle(
        _verseKeyMeta,
        verseKey.isAcceptableOrUnknown(data['verse_key']!, _verseKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_verseKeyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('highlight_color')) {
      context.handle(
        _highlightColorMeta,
        highlightColor.isAcceptableOrUnknown(
          data['highlight_color']!,
          _highlightColorMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Bookmark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bookmark(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      verseKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verse_key'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      highlightColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}highlight_color'],
      ),
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }
}

class Bookmark extends DataClass implements Insertable<Bookmark> {
  final int id;
  final String verseKey;
  final DateTime createdAt;
  final String? note;
  final int? highlightColor;
  const Bookmark({
    required this.id,
    required this.verseKey,
    required this.createdAt,
    this.note,
    this.highlightColor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['verse_key'] = Variable<String>(verseKey);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || highlightColor != null) {
      map['highlight_color'] = Variable<int>(highlightColor);
    }
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      id: Value(id),
      verseKey: Value(verseKey),
      createdAt: Value(createdAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      highlightColor: highlightColor == null && nullToAbsent
          ? const Value.absent()
          : Value(highlightColor),
    );
  }

  factory Bookmark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bookmark(
      id: serializer.fromJson<int>(json['id']),
      verseKey: serializer.fromJson<String>(json['verseKey']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      note: serializer.fromJson<String?>(json['note']),
      highlightColor: serializer.fromJson<int?>(json['highlightColor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'verseKey': serializer.toJson<String>(verseKey),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'note': serializer.toJson<String?>(note),
      'highlightColor': serializer.toJson<int?>(highlightColor),
    };
  }

  Bookmark copyWith({
    int? id,
    String? verseKey,
    DateTime? createdAt,
    Value<String?> note = const Value.absent(),
    Value<int?> highlightColor = const Value.absent(),
  }) => Bookmark(
    id: id ?? this.id,
    verseKey: verseKey ?? this.verseKey,
    createdAt: createdAt ?? this.createdAt,
    note: note.present ? note.value : this.note,
    highlightColor: highlightColor.present
        ? highlightColor.value
        : this.highlightColor,
  );
  Bookmark copyWithCompanion(BookmarksCompanion data) {
    return Bookmark(
      id: data.id.present ? data.id.value : this.id,
      verseKey: data.verseKey.present ? data.verseKey.value : this.verseKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      note: data.note.present ? data.note.value : this.note,
      highlightColor: data.highlightColor.present
          ? data.highlightColor.value
          : this.highlightColor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bookmark(')
          ..write('id: $id, ')
          ..write('verseKey: $verseKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('note: $note, ')
          ..write('highlightColor: $highlightColor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, verseKey, createdAt, note, highlightColor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bookmark &&
          other.id == this.id &&
          other.verseKey == this.verseKey &&
          other.createdAt == this.createdAt &&
          other.note == this.note &&
          other.highlightColor == this.highlightColor);
}

class BookmarksCompanion extends UpdateCompanion<Bookmark> {
  final Value<int> id;
  final Value<String> verseKey;
  final Value<DateTime> createdAt;
  final Value<String?> note;
  final Value<int?> highlightColor;
  const BookmarksCompanion({
    this.id = const Value.absent(),
    this.verseKey = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.note = const Value.absent(),
    this.highlightColor = const Value.absent(),
  });
  BookmarksCompanion.insert({
    this.id = const Value.absent(),
    required String verseKey,
    required DateTime createdAt,
    this.note = const Value.absent(),
    this.highlightColor = const Value.absent(),
  }) : verseKey = Value(verseKey),
       createdAt = Value(createdAt);
  static Insertable<Bookmark> custom({
    Expression<int>? id,
    Expression<String>? verseKey,
    Expression<DateTime>? createdAt,
    Expression<String>? note,
    Expression<int>? highlightColor,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (verseKey != null) 'verse_key': verseKey,
      if (createdAt != null) 'created_at': createdAt,
      if (note != null) 'note': note,
      if (highlightColor != null) 'highlight_color': highlightColor,
    });
  }

  BookmarksCompanion copyWith({
    Value<int>? id,
    Value<String>? verseKey,
    Value<DateTime>? createdAt,
    Value<String?>? note,
    Value<int?>? highlightColor,
  }) {
    return BookmarksCompanion(
      id: id ?? this.id,
      verseKey: verseKey ?? this.verseKey,
      createdAt: createdAt ?? this.createdAt,
      note: note ?? this.note,
      highlightColor: highlightColor ?? this.highlightColor,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (verseKey.present) {
      map['verse_key'] = Variable<String>(verseKey.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (highlightColor.present) {
      map['highlight_color'] = Variable<int>(highlightColor.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('id: $id, ')
          ..write('verseKey: $verseKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('note: $note, ')
          ..write('highlightColor: $highlightColor')
          ..write(')'))
        .toString();
  }
}

class $WirdLogsTable extends WirdLogs with TableInfo<$WirdLogsTable, WirdLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WirdLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pagesReadMeta = const VerificationMeta(
    'pagesRead',
  );
  @override
  late final GeneratedColumn<int> pagesRead = GeneratedColumn<int>(
    'pages_read',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _goalPagesMeta = const VerificationMeta(
    'goalPages',
  );
  @override
  late final GeneratedColumn<int> goalPages = GeneratedColumn<int>(
    'goal_pages',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _lastPageNumberMeta = const VerificationMeta(
    'lastPageNumber',
  );
  @override
  late final GeneratedColumn<int> lastPageNumber = GeneratedColumn<int>(
    'last_page_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _lastVerseKeyMeta = const VerificationMeta(
    'lastVerseKey',
  );
  @override
  late final GeneratedColumn<String> lastVerseKey = GeneratedColumn<String>(
    'last_verse_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    dateKey,
    pagesRead,
    goalPages,
    lastPageNumber,
    lastVerseKey,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wird_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<WirdLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('pages_read')) {
      context.handle(
        _pagesReadMeta,
        pagesRead.isAcceptableOrUnknown(data['pages_read']!, _pagesReadMeta),
      );
    }
    if (data.containsKey('goal_pages')) {
      context.handle(
        _goalPagesMeta,
        goalPages.isAcceptableOrUnknown(data['goal_pages']!, _goalPagesMeta),
      );
    }
    if (data.containsKey('last_page_number')) {
      context.handle(
        _lastPageNumberMeta,
        lastPageNumber.isAcceptableOrUnknown(
          data['last_page_number']!,
          _lastPageNumberMeta,
        ),
      );
    }
    if (data.containsKey('last_verse_key')) {
      context.handle(
        _lastVerseKeyMeta,
        lastVerseKey.isAcceptableOrUnknown(
          data['last_verse_key']!,
          _lastVerseKeyMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dateKey};
  @override
  WirdLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WirdLog(
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      pagesRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pages_read'],
      )!,
      goalPages: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_pages'],
      )!,
      lastPageNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_page_number'],
      )!,
      lastVerseKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_verse_key'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WirdLogsTable createAlias(String alias) {
    return $WirdLogsTable(attachedDatabase, alias);
  }
}

class WirdLog extends DataClass implements Insertable<WirdLog> {
  final String dateKey;
  final int pagesRead;
  final int goalPages;
  final int lastPageNumber;
  final String? lastVerseKey;
  final DateTime updatedAt;
  const WirdLog({
    required this.dateKey,
    required this.pagesRead,
    required this.goalPages,
    required this.lastPageNumber,
    this.lastVerseKey,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date_key'] = Variable<String>(dateKey);
    map['pages_read'] = Variable<int>(pagesRead);
    map['goal_pages'] = Variable<int>(goalPages);
    map['last_page_number'] = Variable<int>(lastPageNumber);
    if (!nullToAbsent || lastVerseKey != null) {
      map['last_verse_key'] = Variable<String>(lastVerseKey);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WirdLogsCompanion toCompanion(bool nullToAbsent) {
    return WirdLogsCompanion(
      dateKey: Value(dateKey),
      pagesRead: Value(pagesRead),
      goalPages: Value(goalPages),
      lastPageNumber: Value(lastPageNumber),
      lastVerseKey: lastVerseKey == null && nullToAbsent
          ? const Value.absent()
          : Value(lastVerseKey),
      updatedAt: Value(updatedAt),
    );
  }

  factory WirdLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WirdLog(
      dateKey: serializer.fromJson<String>(json['dateKey']),
      pagesRead: serializer.fromJson<int>(json['pagesRead']),
      goalPages: serializer.fromJson<int>(json['goalPages']),
      lastPageNumber: serializer.fromJson<int>(json['lastPageNumber']),
      lastVerseKey: serializer.fromJson<String?>(json['lastVerseKey']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dateKey': serializer.toJson<String>(dateKey),
      'pagesRead': serializer.toJson<int>(pagesRead),
      'goalPages': serializer.toJson<int>(goalPages),
      'lastPageNumber': serializer.toJson<int>(lastPageNumber),
      'lastVerseKey': serializer.toJson<String?>(lastVerseKey),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WirdLog copyWith({
    String? dateKey,
    int? pagesRead,
    int? goalPages,
    int? lastPageNumber,
    Value<String?> lastVerseKey = const Value.absent(),
    DateTime? updatedAt,
  }) => WirdLog(
    dateKey: dateKey ?? this.dateKey,
    pagesRead: pagesRead ?? this.pagesRead,
    goalPages: goalPages ?? this.goalPages,
    lastPageNumber: lastPageNumber ?? this.lastPageNumber,
    lastVerseKey: lastVerseKey.present ? lastVerseKey.value : this.lastVerseKey,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WirdLog copyWithCompanion(WirdLogsCompanion data) {
    return WirdLog(
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      pagesRead: data.pagesRead.present ? data.pagesRead.value : this.pagesRead,
      goalPages: data.goalPages.present ? data.goalPages.value : this.goalPages,
      lastPageNumber: data.lastPageNumber.present
          ? data.lastPageNumber.value
          : this.lastPageNumber,
      lastVerseKey: data.lastVerseKey.present
          ? data.lastVerseKey.value
          : this.lastVerseKey,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WirdLog(')
          ..write('dateKey: $dateKey, ')
          ..write('pagesRead: $pagesRead, ')
          ..write('goalPages: $goalPages, ')
          ..write('lastPageNumber: $lastPageNumber, ')
          ..write('lastVerseKey: $lastVerseKey, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    dateKey,
    pagesRead,
    goalPages,
    lastPageNumber,
    lastVerseKey,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WirdLog &&
          other.dateKey == this.dateKey &&
          other.pagesRead == this.pagesRead &&
          other.goalPages == this.goalPages &&
          other.lastPageNumber == this.lastPageNumber &&
          other.lastVerseKey == this.lastVerseKey &&
          other.updatedAt == this.updatedAt);
}

class WirdLogsCompanion extends UpdateCompanion<WirdLog> {
  final Value<String> dateKey;
  final Value<int> pagesRead;
  final Value<int> goalPages;
  final Value<int> lastPageNumber;
  final Value<String?> lastVerseKey;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WirdLogsCompanion({
    this.dateKey = const Value.absent(),
    this.pagesRead = const Value.absent(),
    this.goalPages = const Value.absent(),
    this.lastPageNumber = const Value.absent(),
    this.lastVerseKey = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WirdLogsCompanion.insert({
    required String dateKey,
    this.pagesRead = const Value.absent(),
    this.goalPages = const Value.absent(),
    this.lastPageNumber = const Value.absent(),
    this.lastVerseKey = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : dateKey = Value(dateKey),
       updatedAt = Value(updatedAt);
  static Insertable<WirdLog> custom({
    Expression<String>? dateKey,
    Expression<int>? pagesRead,
    Expression<int>? goalPages,
    Expression<int>? lastPageNumber,
    Expression<String>? lastVerseKey,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dateKey != null) 'date_key': dateKey,
      if (pagesRead != null) 'pages_read': pagesRead,
      if (goalPages != null) 'goal_pages': goalPages,
      if (lastPageNumber != null) 'last_page_number': lastPageNumber,
      if (lastVerseKey != null) 'last_verse_key': lastVerseKey,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WirdLogsCompanion copyWith({
    Value<String>? dateKey,
    Value<int>? pagesRead,
    Value<int>? goalPages,
    Value<int>? lastPageNumber,
    Value<String?>? lastVerseKey,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WirdLogsCompanion(
      dateKey: dateKey ?? this.dateKey,
      pagesRead: pagesRead ?? this.pagesRead,
      goalPages: goalPages ?? this.goalPages,
      lastPageNumber: lastPageNumber ?? this.lastPageNumber,
      lastVerseKey: lastVerseKey ?? this.lastVerseKey,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (pagesRead.present) {
      map['pages_read'] = Variable<int>(pagesRead.value);
    }
    if (goalPages.present) {
      map['goal_pages'] = Variable<int>(goalPages.value);
    }
    if (lastPageNumber.present) {
      map['last_page_number'] = Variable<int>(lastPageNumber.value);
    }
    if (lastVerseKey.present) {
      map['last_verse_key'] = Variable<String>(lastVerseKey.value);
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
    return (StringBuffer('WirdLogsCompanion(')
          ..write('dateKey: $dateKey, ')
          ..write('pagesRead: $pagesRead, ')
          ..write('goalPages: $goalPages, ')
          ..write('lastPageNumber: $lastPageNumber, ')
          ..write('lastVerseKey: $lastVerseKey, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingProgressTable extends ReadingProgress
    with TableInfo<$ReadingProgressTable, ReadingProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastVerseKeyMeta = const VerificationMeta(
    'lastVerseKey',
  );
  @override
  late final GeneratedColumn<String> lastVerseKey = GeneratedColumn<String>(
    'last_verse_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastChapterIdMeta = const VerificationMeta(
    'lastChapterId',
  );
  @override
  late final GeneratedColumn<int> lastChapterId = GeneratedColumn<int>(
    'last_chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scrollPositionMeta = const VerificationMeta(
    'scrollPosition',
  );
  @override
  late final GeneratedColumn<double> scrollPosition = GeneratedColumn<double>(
    'scroll_position',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    lastVerseKey,
    lastChapterId,
    scrollPosition,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('last_verse_key')) {
      context.handle(
        _lastVerseKeyMeta,
        lastVerseKey.isAcceptableOrUnknown(
          data['last_verse_key']!,
          _lastVerseKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastVerseKeyMeta);
    }
    if (data.containsKey('last_chapter_id')) {
      context.handle(
        _lastChapterIdMeta,
        lastChapterId.isAcceptableOrUnknown(
          data['last_chapter_id']!,
          _lastChapterIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastChapterIdMeta);
    }
    if (data.containsKey('scroll_position')) {
      context.handle(
        _scrollPositionMeta,
        scrollPosition.isAcceptableOrUnknown(
          data['scroll_position']!,
          _scrollPositionMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingProgressData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lastVerseKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_verse_key'],
      )!,
      lastChapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_chapter_id'],
      )!,
      scrollPosition: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}scroll_position'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReadingProgressTable createAlias(String alias) {
    return $ReadingProgressTable(attachedDatabase, alias);
  }
}

class ReadingProgressData extends DataClass
    implements Insertable<ReadingProgressData> {
  final int id;
  final String lastVerseKey;
  final int lastChapterId;
  final double scrollPosition;
  final DateTime updatedAt;
  const ReadingProgressData({
    required this.id,
    required this.lastVerseKey,
    required this.lastChapterId,
    required this.scrollPosition,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['last_verse_key'] = Variable<String>(lastVerseKey);
    map['last_chapter_id'] = Variable<int>(lastChapterId);
    map['scroll_position'] = Variable<double>(scrollPosition);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ReadingProgressCompanion toCompanion(bool nullToAbsent) {
    return ReadingProgressCompanion(
      id: Value(id),
      lastVerseKey: Value(lastVerseKey),
      lastChapterId: Value(lastChapterId),
      scrollPosition: Value(scrollPosition),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReadingProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingProgressData(
      id: serializer.fromJson<int>(json['id']),
      lastVerseKey: serializer.fromJson<String>(json['lastVerseKey']),
      lastChapterId: serializer.fromJson<int>(json['lastChapterId']),
      scrollPosition: serializer.fromJson<double>(json['scrollPosition']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lastVerseKey': serializer.toJson<String>(lastVerseKey),
      'lastChapterId': serializer.toJson<int>(lastChapterId),
      'scrollPosition': serializer.toJson<double>(scrollPosition),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ReadingProgressData copyWith({
    int? id,
    String? lastVerseKey,
    int? lastChapterId,
    double? scrollPosition,
    DateTime? updatedAt,
  }) => ReadingProgressData(
    id: id ?? this.id,
    lastVerseKey: lastVerseKey ?? this.lastVerseKey,
    lastChapterId: lastChapterId ?? this.lastChapterId,
    scrollPosition: scrollPosition ?? this.scrollPosition,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ReadingProgressData copyWithCompanion(ReadingProgressCompanion data) {
    return ReadingProgressData(
      id: data.id.present ? data.id.value : this.id,
      lastVerseKey: data.lastVerseKey.present
          ? data.lastVerseKey.value
          : this.lastVerseKey,
      lastChapterId: data.lastChapterId.present
          ? data.lastChapterId.value
          : this.lastChapterId,
      scrollPosition: data.scrollPosition.present
          ? data.scrollPosition.value
          : this.scrollPosition,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressData(')
          ..write('id: $id, ')
          ..write('lastVerseKey: $lastVerseKey, ')
          ..write('lastChapterId: $lastChapterId, ')
          ..write('scrollPosition: $scrollPosition, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, lastVerseKey, lastChapterId, scrollPosition, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingProgressData &&
          other.id == this.id &&
          other.lastVerseKey == this.lastVerseKey &&
          other.lastChapterId == this.lastChapterId &&
          other.scrollPosition == this.scrollPosition &&
          other.updatedAt == this.updatedAt);
}

class ReadingProgressCompanion extends UpdateCompanion<ReadingProgressData> {
  final Value<int> id;
  final Value<String> lastVerseKey;
  final Value<int> lastChapterId;
  final Value<double> scrollPosition;
  final Value<DateTime> updatedAt;
  const ReadingProgressCompanion({
    this.id = const Value.absent(),
    this.lastVerseKey = const Value.absent(),
    this.lastChapterId = const Value.absent(),
    this.scrollPosition = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ReadingProgressCompanion.insert({
    this.id = const Value.absent(),
    required String lastVerseKey,
    required int lastChapterId,
    this.scrollPosition = const Value.absent(),
    required DateTime updatedAt,
  }) : lastVerseKey = Value(lastVerseKey),
       lastChapterId = Value(lastChapterId),
       updatedAt = Value(updatedAt);
  static Insertable<ReadingProgressData> custom({
    Expression<int>? id,
    Expression<String>? lastVerseKey,
    Expression<int>? lastChapterId,
    Expression<double>? scrollPosition,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lastVerseKey != null) 'last_verse_key': lastVerseKey,
      if (lastChapterId != null) 'last_chapter_id': lastChapterId,
      if (scrollPosition != null) 'scroll_position': scrollPosition,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ReadingProgressCompanion copyWith({
    Value<int>? id,
    Value<String>? lastVerseKey,
    Value<int>? lastChapterId,
    Value<double>? scrollPosition,
    Value<DateTime>? updatedAt,
  }) {
    return ReadingProgressCompanion(
      id: id ?? this.id,
      lastVerseKey: lastVerseKey ?? this.lastVerseKey,
      lastChapterId: lastChapterId ?? this.lastChapterId,
      scrollPosition: scrollPosition ?? this.scrollPosition,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lastVerseKey.present) {
      map['last_verse_key'] = Variable<String>(lastVerseKey.value);
    }
    if (lastChapterId.present) {
      map['last_chapter_id'] = Variable<int>(lastChapterId.value);
    }
    if (scrollPosition.present) {
      map['scroll_position'] = Variable<double>(scrollPosition.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressCompanion(')
          ..write('id: $id, ')
          ..write('lastVerseKey: $lastVerseKey, ')
          ..write('lastChapterId: $lastChapterId, ')
          ..write('scrollPosition: $scrollPosition, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $DownloadsTable extends Downloads
    with TableInfo<$DownloadsTable, Download> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _reciterIdMeta = const VerificationMeta(
    'reciterId',
  );
  @override
  late final GeneratedColumn<int> reciterId = GeneratedColumn<int>(
    'reciter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recitationTypeMeta = const VerificationMeta(
    'recitationType',
  );
  @override
  late final GeneratedColumn<String> recitationType = GeneratedColumn<String>(
    'recitation_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _bytesDownloadedMeta = const VerificationMeta(
    'bytesDownloaded',
  );
  @override
  late final GeneratedColumn<int> bytesDownloaded = GeneratedColumn<int>(
    'bytes_downloaded',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _downloadStatusMeta = const VerificationMeta(
    'downloadStatus',
  );
  @override
  late final GeneratedColumn<String> downloadStatus = GeneratedColumn<String>(
    'download_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    reciterId,
    chapterId,
    recitationType,
    filePath,
    fileSize,
    bytesDownloaded,
    downloadStatus,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'downloads';
  @override
  VerificationContext validateIntegrity(
    Insertable<Download> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('reciter_id')) {
      context.handle(
        _reciterIdMeta,
        reciterId.isAcceptableOrUnknown(data['reciter_id']!, _reciterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reciterIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('recitation_type')) {
      context.handle(
        _recitationTypeMeta,
        recitationType.isAcceptableOrUnknown(
          data['recitation_type']!,
          _recitationTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recitationTypeMeta);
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
    if (data.containsKey('bytes_downloaded')) {
      context.handle(
        _bytesDownloadedMeta,
        bytesDownloaded.isAcceptableOrUnknown(
          data['bytes_downloaded']!,
          _bytesDownloadedMeta,
        ),
      );
    }
    if (data.containsKey('download_status')) {
      context.handle(
        _downloadStatusMeta,
        downloadStatus.isAcceptableOrUnknown(
          data['download_status']!,
          _downloadStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_downloadStatusMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {reciterId, chapterId, recitationType},
  ];
  @override
  Download map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Download(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      reciterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reciter_id'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_id'],
      )!,
      recitationType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recitation_type'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      )!,
      bytesDownloaded: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bytes_downloaded'],
      )!,
      downloadStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}download_status'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DownloadsTable createAlias(String alias) {
    return $DownloadsTable(attachedDatabase, alias);
  }
}

class Download extends DataClass implements Insertable<Download> {
  final int id;
  final int reciterId;
  final int chapterId;
  final String recitationType;
  final String filePath;
  final int fileSize;
  final int bytesDownloaded;
  final String downloadStatus;
  final DateTime updatedAt;
  const Download({
    required this.id,
    required this.reciterId,
    required this.chapterId,
    required this.recitationType,
    required this.filePath,
    required this.fileSize,
    required this.bytesDownloaded,
    required this.downloadStatus,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['reciter_id'] = Variable<int>(reciterId);
    map['chapter_id'] = Variable<int>(chapterId);
    map['recitation_type'] = Variable<String>(recitationType);
    map['file_path'] = Variable<String>(filePath);
    map['file_size'] = Variable<int>(fileSize);
    map['bytes_downloaded'] = Variable<int>(bytesDownloaded);
    map['download_status'] = Variable<String>(downloadStatus);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DownloadsCompanion toCompanion(bool nullToAbsent) {
    return DownloadsCompanion(
      id: Value(id),
      reciterId: Value(reciterId),
      chapterId: Value(chapterId),
      recitationType: Value(recitationType),
      filePath: Value(filePath),
      fileSize: Value(fileSize),
      bytesDownloaded: Value(bytesDownloaded),
      downloadStatus: Value(downloadStatus),
      updatedAt: Value(updatedAt),
    );
  }

  factory Download.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Download(
      id: serializer.fromJson<int>(json['id']),
      reciterId: serializer.fromJson<int>(json['reciterId']),
      chapterId: serializer.fromJson<int>(json['chapterId']),
      recitationType: serializer.fromJson<String>(json['recitationType']),
      filePath: serializer.fromJson<String>(json['filePath']),
      fileSize: serializer.fromJson<int>(json['fileSize']),
      bytesDownloaded: serializer.fromJson<int>(json['bytesDownloaded']),
      downloadStatus: serializer.fromJson<String>(json['downloadStatus']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'reciterId': serializer.toJson<int>(reciterId),
      'chapterId': serializer.toJson<int>(chapterId),
      'recitationType': serializer.toJson<String>(recitationType),
      'filePath': serializer.toJson<String>(filePath),
      'fileSize': serializer.toJson<int>(fileSize),
      'bytesDownloaded': serializer.toJson<int>(bytesDownloaded),
      'downloadStatus': serializer.toJson<String>(downloadStatus),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Download copyWith({
    int? id,
    int? reciterId,
    int? chapterId,
    String? recitationType,
    String? filePath,
    int? fileSize,
    int? bytesDownloaded,
    String? downloadStatus,
    DateTime? updatedAt,
  }) => Download(
    id: id ?? this.id,
    reciterId: reciterId ?? this.reciterId,
    chapterId: chapterId ?? this.chapterId,
    recitationType: recitationType ?? this.recitationType,
    filePath: filePath ?? this.filePath,
    fileSize: fileSize ?? this.fileSize,
    bytesDownloaded: bytesDownloaded ?? this.bytesDownloaded,
    downloadStatus: downloadStatus ?? this.downloadStatus,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Download copyWithCompanion(DownloadsCompanion data) {
    return Download(
      id: data.id.present ? data.id.value : this.id,
      reciterId: data.reciterId.present ? data.reciterId.value : this.reciterId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      recitationType: data.recitationType.present
          ? data.recitationType.value
          : this.recitationType,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      bytesDownloaded: data.bytesDownloaded.present
          ? data.bytesDownloaded.value
          : this.bytesDownloaded,
      downloadStatus: data.downloadStatus.present
          ? data.downloadStatus.value
          : this.downloadStatus,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Download(')
          ..write('id: $id, ')
          ..write('reciterId: $reciterId, ')
          ..write('chapterId: $chapterId, ')
          ..write('recitationType: $recitationType, ')
          ..write('filePath: $filePath, ')
          ..write('fileSize: $fileSize, ')
          ..write('bytesDownloaded: $bytesDownloaded, ')
          ..write('downloadStatus: $downloadStatus, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    reciterId,
    chapterId,
    recitationType,
    filePath,
    fileSize,
    bytesDownloaded,
    downloadStatus,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Download &&
          other.id == this.id &&
          other.reciterId == this.reciterId &&
          other.chapterId == this.chapterId &&
          other.recitationType == this.recitationType &&
          other.filePath == this.filePath &&
          other.fileSize == this.fileSize &&
          other.bytesDownloaded == this.bytesDownloaded &&
          other.downloadStatus == this.downloadStatus &&
          other.updatedAt == this.updatedAt);
}

class DownloadsCompanion extends UpdateCompanion<Download> {
  final Value<int> id;
  final Value<int> reciterId;
  final Value<int> chapterId;
  final Value<String> recitationType;
  final Value<String> filePath;
  final Value<int> fileSize;
  final Value<int> bytesDownloaded;
  final Value<String> downloadStatus;
  final Value<DateTime> updatedAt;
  const DownloadsCompanion({
    this.id = const Value.absent(),
    this.reciterId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.recitationType = const Value.absent(),
    this.filePath = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.bytesDownloaded = const Value.absent(),
    this.downloadStatus = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DownloadsCompanion.insert({
    this.id = const Value.absent(),
    required int reciterId,
    required int chapterId,
    required String recitationType,
    required String filePath,
    this.fileSize = const Value.absent(),
    this.bytesDownloaded = const Value.absent(),
    required String downloadStatus,
    required DateTime updatedAt,
  }) : reciterId = Value(reciterId),
       chapterId = Value(chapterId),
       recitationType = Value(recitationType),
       filePath = Value(filePath),
       downloadStatus = Value(downloadStatus),
       updatedAt = Value(updatedAt);
  static Insertable<Download> custom({
    Expression<int>? id,
    Expression<int>? reciterId,
    Expression<int>? chapterId,
    Expression<String>? recitationType,
    Expression<String>? filePath,
    Expression<int>? fileSize,
    Expression<int>? bytesDownloaded,
    Expression<String>? downloadStatus,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (reciterId != null) 'reciter_id': reciterId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (recitationType != null) 'recitation_type': recitationType,
      if (filePath != null) 'file_path': filePath,
      if (fileSize != null) 'file_size': fileSize,
      if (bytesDownloaded != null) 'bytes_downloaded': bytesDownloaded,
      if (downloadStatus != null) 'download_status': downloadStatus,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DownloadsCompanion copyWith({
    Value<int>? id,
    Value<int>? reciterId,
    Value<int>? chapterId,
    Value<String>? recitationType,
    Value<String>? filePath,
    Value<int>? fileSize,
    Value<int>? bytesDownloaded,
    Value<String>? downloadStatus,
    Value<DateTime>? updatedAt,
  }) {
    return DownloadsCompanion(
      id: id ?? this.id,
      reciterId: reciterId ?? this.reciterId,
      chapterId: chapterId ?? this.chapterId,
      recitationType: recitationType ?? this.recitationType,
      filePath: filePath ?? this.filePath,
      fileSize: fileSize ?? this.fileSize,
      bytesDownloaded: bytesDownloaded ?? this.bytesDownloaded,
      downloadStatus: downloadStatus ?? this.downloadStatus,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (reciterId.present) {
      map['reciter_id'] = Variable<int>(reciterId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (recitationType.present) {
      map['recitation_type'] = Variable<String>(recitationType.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (bytesDownloaded.present) {
      map['bytes_downloaded'] = Variable<int>(bytesDownloaded.value);
    }
    if (downloadStatus.present) {
      map['download_status'] = Variable<String>(downloadStatus.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadsCompanion(')
          ..write('id: $id, ')
          ..write('reciterId: $reciterId, ')
          ..write('chapterId: $chapterId, ')
          ..write('recitationType: $recitationType, ')
          ..write('filePath: $filePath, ')
          ..write('fileSize: $fileSize, ')
          ..write('bytesDownloaded: $bytesDownloaded, ')
          ..write('downloadStatus: $downloadStatus, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTable extends SyncState
    with TableInfo<$SyncStateTable, SyncStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _resourceFilterMeta = const VerificationMeta(
    'resourceFilter',
  );
  @override
  late final GeneratedColumn<String> resourceFilter = GeneratedColumn<String>(
    'resource_filter',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _syncTokenMeta = const VerificationMeta(
    'syncToken',
  );
  @override
  late final GeneratedColumn<String> syncToken = GeneratedColumn<String>(
    'sync_token',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSuccessfulSyncMeta =
      const VerificationMeta('lastSuccessfulSync');
  @override
  late final GeneratedColumn<DateTime> lastSuccessfulSync =
      GeneratedColumn<DateTime>(
        'last_successful_sync',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('idle'),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    resourceFilter,
    syncToken,
    lastSuccessfulSync,
    status,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncStateData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('resource_filter')) {
      context.handle(
        _resourceFilterMeta,
        resourceFilter.isAcceptableOrUnknown(
          data['resource_filter']!,
          _resourceFilterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_resourceFilterMeta);
    }
    if (data.containsKey('sync_token')) {
      context.handle(
        _syncTokenMeta,
        syncToken.isAcceptableOrUnknown(data['sync_token']!, _syncTokenMeta),
      );
    }
    if (data.containsKey('last_successful_sync')) {
      context.handle(
        _lastSuccessfulSyncMeta,
        lastSuccessfulSync.isAcceptableOrUnknown(
          data['last_successful_sync']!,
          _lastSuccessfulSyncMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      resourceFilter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resource_filter'],
      )!,
      syncToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_token'],
      ),
      lastSuccessfulSync: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_successful_sync'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $SyncStateTable createAlias(String alias) {
    return $SyncStateTable(attachedDatabase, alias);
  }
}

class SyncStateData extends DataClass implements Insertable<SyncStateData> {
  final int id;
  final String resourceFilter;
  final String? syncToken;
  final DateTime? lastSuccessfulSync;
  final String status;
  final String? lastError;
  const SyncStateData({
    required this.id,
    required this.resourceFilter,
    this.syncToken,
    this.lastSuccessfulSync,
    required this.status,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['resource_filter'] = Variable<String>(resourceFilter);
    if (!nullToAbsent || syncToken != null) {
      map['sync_token'] = Variable<String>(syncToken);
    }
    if (!nullToAbsent || lastSuccessfulSync != null) {
      map['last_successful_sync'] = Variable<DateTime>(lastSuccessfulSync);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  SyncStateCompanion toCompanion(bool nullToAbsent) {
    return SyncStateCompanion(
      id: Value(id),
      resourceFilter: Value(resourceFilter),
      syncToken: syncToken == null && nullToAbsent
          ? const Value.absent()
          : Value(syncToken),
      lastSuccessfulSync: lastSuccessfulSync == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSuccessfulSync),
      status: Value(status),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory SyncStateData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateData(
      id: serializer.fromJson<int>(json['id']),
      resourceFilter: serializer.fromJson<String>(json['resourceFilter']),
      syncToken: serializer.fromJson<String?>(json['syncToken']),
      lastSuccessfulSync: serializer.fromJson<DateTime?>(
        json['lastSuccessfulSync'],
      ),
      status: serializer.fromJson<String>(json['status']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'resourceFilter': serializer.toJson<String>(resourceFilter),
      'syncToken': serializer.toJson<String?>(syncToken),
      'lastSuccessfulSync': serializer.toJson<DateTime?>(lastSuccessfulSync),
      'status': serializer.toJson<String>(status),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  SyncStateData copyWith({
    int? id,
    String? resourceFilter,
    Value<String?> syncToken = const Value.absent(),
    Value<DateTime?> lastSuccessfulSync = const Value.absent(),
    String? status,
    Value<String?> lastError = const Value.absent(),
  }) => SyncStateData(
    id: id ?? this.id,
    resourceFilter: resourceFilter ?? this.resourceFilter,
    syncToken: syncToken.present ? syncToken.value : this.syncToken,
    lastSuccessfulSync: lastSuccessfulSync.present
        ? lastSuccessfulSync.value
        : this.lastSuccessfulSync,
    status: status ?? this.status,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  SyncStateData copyWithCompanion(SyncStateCompanion data) {
    return SyncStateData(
      id: data.id.present ? data.id.value : this.id,
      resourceFilter: data.resourceFilter.present
          ? data.resourceFilter.value
          : this.resourceFilter,
      syncToken: data.syncToken.present ? data.syncToken.value : this.syncToken,
      lastSuccessfulSync: data.lastSuccessfulSync.present
          ? data.lastSuccessfulSync.value
          : this.lastSuccessfulSync,
      status: data.status.present ? data.status.value : this.status,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateData(')
          ..write('id: $id, ')
          ..write('resourceFilter: $resourceFilter, ')
          ..write('syncToken: $syncToken, ')
          ..write('lastSuccessfulSync: $lastSuccessfulSync, ')
          ..write('status: $status, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    resourceFilter,
    syncToken,
    lastSuccessfulSync,
    status,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateData &&
          other.id == this.id &&
          other.resourceFilter == this.resourceFilter &&
          other.syncToken == this.syncToken &&
          other.lastSuccessfulSync == this.lastSuccessfulSync &&
          other.status == this.status &&
          other.lastError == this.lastError);
}

class SyncStateCompanion extends UpdateCompanion<SyncStateData> {
  final Value<int> id;
  final Value<String> resourceFilter;
  final Value<String?> syncToken;
  final Value<DateTime?> lastSuccessfulSync;
  final Value<String> status;
  final Value<String?> lastError;
  const SyncStateCompanion({
    this.id = const Value.absent(),
    this.resourceFilter = const Value.absent(),
    this.syncToken = const Value.absent(),
    this.lastSuccessfulSync = const Value.absent(),
    this.status = const Value.absent(),
    this.lastError = const Value.absent(),
  });
  SyncStateCompanion.insert({
    this.id = const Value.absent(),
    required String resourceFilter,
    this.syncToken = const Value.absent(),
    this.lastSuccessfulSync = const Value.absent(),
    this.status = const Value.absent(),
    this.lastError = const Value.absent(),
  }) : resourceFilter = Value(resourceFilter);
  static Insertable<SyncStateData> custom({
    Expression<int>? id,
    Expression<String>? resourceFilter,
    Expression<String>? syncToken,
    Expression<DateTime>? lastSuccessfulSync,
    Expression<String>? status,
    Expression<String>? lastError,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (resourceFilter != null) 'resource_filter': resourceFilter,
      if (syncToken != null) 'sync_token': syncToken,
      if (lastSuccessfulSync != null)
        'last_successful_sync': lastSuccessfulSync,
      if (status != null) 'status': status,
      if (lastError != null) 'last_error': lastError,
    });
  }

  SyncStateCompanion copyWith({
    Value<int>? id,
    Value<String>? resourceFilter,
    Value<String?>? syncToken,
    Value<DateTime?>? lastSuccessfulSync,
    Value<String>? status,
    Value<String?>? lastError,
  }) {
    return SyncStateCompanion(
      id: id ?? this.id,
      resourceFilter: resourceFilter ?? this.resourceFilter,
      syncToken: syncToken ?? this.syncToken,
      lastSuccessfulSync: lastSuccessfulSync ?? this.lastSuccessfulSync,
      status: status ?? this.status,
      lastError: lastError ?? this.lastError,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (resourceFilter.present) {
      map['resource_filter'] = Variable<String>(resourceFilter.value);
    }
    if (syncToken.present) {
      map['sync_token'] = Variable<String>(syncToken.value);
    }
    if (lastSuccessfulSync.present) {
      map['last_successful_sync'] = Variable<DateTime>(
        lastSuccessfulSync.value,
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateCompanion(')
          ..write('id: $id, ')
          ..write('resourceFilter: $resourceFilter, ')
          ..write('syncToken: $syncToken, ')
          ..write('lastSuccessfulSync: $lastSuccessfulSync, ')
          ..write('status: $status, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }
}

class $QuranResourcesCatalogTable extends QuranResourcesCatalog
    with TableInfo<$QuranResourcesCatalogTable, QuranResourcesCatalogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuranResourcesCatalogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _resourceTypeMeta = const VerificationMeta(
    'resourceType',
  );
  @override
  late final GeneratedColumn<String> resourceType = GeneratedColumn<String>(
    'resource_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resourceIdMeta = const VerificationMeta(
    'resourceId',
  );
  @override
  late final GeneratedColumn<int> resourceId = GeneratedColumn<int>(
    'resource_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorNameMeta = const VerificationMeta(
    'authorName',
  );
  @override
  late final GeneratedColumn<String> authorName = GeneratedColumn<String>(
    'author_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageNameMeta = const VerificationMeta(
    'languageName',
  );
  @override
  late final GeneratedColumn<String> languageName = GeneratedColumn<String>(
    'language_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    resourceType,
    resourceId,
    name,
    authorName,
    languageName,
    slug,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quran_resources_catalog';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuranResourcesCatalogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('resource_type')) {
      context.handle(
        _resourceTypeMeta,
        resourceType.isAcceptableOrUnknown(
          data['resource_type']!,
          _resourceTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_resourceTypeMeta);
    }
    if (data.containsKey('resource_id')) {
      context.handle(
        _resourceIdMeta,
        resourceId.isAcceptableOrUnknown(data['resource_id']!, _resourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_resourceIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('author_name')) {
      context.handle(
        _authorNameMeta,
        authorName.isAcceptableOrUnknown(data['author_name']!, _authorNameMeta),
      );
    }
    if (data.containsKey('language_name')) {
      context.handle(
        _languageNameMeta,
        languageName.isAcceptableOrUnknown(
          data['language_name']!,
          _languageNameMeta,
        ),
      );
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {resourceType, resourceId};
  @override
  QuranResourcesCatalogData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuranResourcesCatalogData(
      resourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resource_type'],
      )!,
      resourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resource_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      authorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_name'],
      ),
      languageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_name'],
      ),
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      ),
    );
  }

  @override
  $QuranResourcesCatalogTable createAlias(String alias) {
    return $QuranResourcesCatalogTable(attachedDatabase, alias);
  }
}

class QuranResourcesCatalogData extends DataClass
    implements Insertable<QuranResourcesCatalogData> {
  final String resourceType;
  final int resourceId;
  final String name;
  final String? authorName;
  final String? languageName;
  final String? slug;
  const QuranResourcesCatalogData({
    required this.resourceType,
    required this.resourceId,
    required this.name,
    this.authorName,
    this.languageName,
    this.slug,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['resource_type'] = Variable<String>(resourceType);
    map['resource_id'] = Variable<int>(resourceId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || authorName != null) {
      map['author_name'] = Variable<String>(authorName);
    }
    if (!nullToAbsent || languageName != null) {
      map['language_name'] = Variable<String>(languageName);
    }
    if (!nullToAbsent || slug != null) {
      map['slug'] = Variable<String>(slug);
    }
    return map;
  }

  QuranResourcesCatalogCompanion toCompanion(bool nullToAbsent) {
    return QuranResourcesCatalogCompanion(
      resourceType: Value(resourceType),
      resourceId: Value(resourceId),
      name: Value(name),
      authorName: authorName == null && nullToAbsent
          ? const Value.absent()
          : Value(authorName),
      languageName: languageName == null && nullToAbsent
          ? const Value.absent()
          : Value(languageName),
      slug: slug == null && nullToAbsent ? const Value.absent() : Value(slug),
    );
  }

  factory QuranResourcesCatalogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuranResourcesCatalogData(
      resourceType: serializer.fromJson<String>(json['resourceType']),
      resourceId: serializer.fromJson<int>(json['resourceId']),
      name: serializer.fromJson<String>(json['name']),
      authorName: serializer.fromJson<String?>(json['authorName']),
      languageName: serializer.fromJson<String?>(json['languageName']),
      slug: serializer.fromJson<String?>(json['slug']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'resourceType': serializer.toJson<String>(resourceType),
      'resourceId': serializer.toJson<int>(resourceId),
      'name': serializer.toJson<String>(name),
      'authorName': serializer.toJson<String?>(authorName),
      'languageName': serializer.toJson<String?>(languageName),
      'slug': serializer.toJson<String?>(slug),
    };
  }

  QuranResourcesCatalogData copyWith({
    String? resourceType,
    int? resourceId,
    String? name,
    Value<String?> authorName = const Value.absent(),
    Value<String?> languageName = const Value.absent(),
    Value<String?> slug = const Value.absent(),
  }) => QuranResourcesCatalogData(
    resourceType: resourceType ?? this.resourceType,
    resourceId: resourceId ?? this.resourceId,
    name: name ?? this.name,
    authorName: authorName.present ? authorName.value : this.authorName,
    languageName: languageName.present ? languageName.value : this.languageName,
    slug: slug.present ? slug.value : this.slug,
  );
  QuranResourcesCatalogData copyWithCompanion(
    QuranResourcesCatalogCompanion data,
  ) {
    return QuranResourcesCatalogData(
      resourceType: data.resourceType.present
          ? data.resourceType.value
          : this.resourceType,
      resourceId: data.resourceId.present
          ? data.resourceId.value
          : this.resourceId,
      name: data.name.present ? data.name.value : this.name,
      authorName: data.authorName.present
          ? data.authorName.value
          : this.authorName,
      languageName: data.languageName.present
          ? data.languageName.value
          : this.languageName,
      slug: data.slug.present ? data.slug.value : this.slug,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuranResourcesCatalogData(')
          ..write('resourceType: $resourceType, ')
          ..write('resourceId: $resourceId, ')
          ..write('name: $name, ')
          ..write('authorName: $authorName, ')
          ..write('languageName: $languageName, ')
          ..write('slug: $slug')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    resourceType,
    resourceId,
    name,
    authorName,
    languageName,
    slug,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuranResourcesCatalogData &&
          other.resourceType == this.resourceType &&
          other.resourceId == this.resourceId &&
          other.name == this.name &&
          other.authorName == this.authorName &&
          other.languageName == this.languageName &&
          other.slug == this.slug);
}

class QuranResourcesCatalogCompanion
    extends UpdateCompanion<QuranResourcesCatalogData> {
  final Value<String> resourceType;
  final Value<int> resourceId;
  final Value<String> name;
  final Value<String?> authorName;
  final Value<String?> languageName;
  final Value<String?> slug;
  final Value<int> rowid;
  const QuranResourcesCatalogCompanion({
    this.resourceType = const Value.absent(),
    this.resourceId = const Value.absent(),
    this.name = const Value.absent(),
    this.authorName = const Value.absent(),
    this.languageName = const Value.absent(),
    this.slug = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuranResourcesCatalogCompanion.insert({
    required String resourceType,
    required int resourceId,
    required String name,
    this.authorName = const Value.absent(),
    this.languageName = const Value.absent(),
    this.slug = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : resourceType = Value(resourceType),
       resourceId = Value(resourceId),
       name = Value(name);
  static Insertable<QuranResourcesCatalogData> custom({
    Expression<String>? resourceType,
    Expression<int>? resourceId,
    Expression<String>? name,
    Expression<String>? authorName,
    Expression<String>? languageName,
    Expression<String>? slug,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (resourceType != null) 'resource_type': resourceType,
      if (resourceId != null) 'resource_id': resourceId,
      if (name != null) 'name': name,
      if (authorName != null) 'author_name': authorName,
      if (languageName != null) 'language_name': languageName,
      if (slug != null) 'slug': slug,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuranResourcesCatalogCompanion copyWith({
    Value<String>? resourceType,
    Value<int>? resourceId,
    Value<String>? name,
    Value<String?>? authorName,
    Value<String?>? languageName,
    Value<String?>? slug,
    Value<int>? rowid,
  }) {
    return QuranResourcesCatalogCompanion(
      resourceType: resourceType ?? this.resourceType,
      resourceId: resourceId ?? this.resourceId,
      name: name ?? this.name,
      authorName: authorName ?? this.authorName,
      languageName: languageName ?? this.languageName,
      slug: slug ?? this.slug,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (resourceType.present) {
      map['resource_type'] = Variable<String>(resourceType.value);
    }
    if (resourceId.present) {
      map['resource_id'] = Variable<int>(resourceId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (authorName.present) {
      map['author_name'] = Variable<String>(authorName.value);
    }
    if (languageName.present) {
      map['language_name'] = Variable<String>(languageName.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuranResourcesCatalogCompanion(')
          ..write('resourceType: $resourceType, ')
          ..write('resourceId: $resourceId, ')
          ..write('name: $name, ')
          ..write('authorName: $authorName, ')
          ..write('languageName: $languageName, ')
          ..write('slug: $slug, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AyahReflectionsTable extends AyahReflections
    with TableInfo<$AyahReflectionsTable, AyahReflection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AyahReflectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _surahNumberMeta = const VerificationMeta(
    'surahNumber',
  );
  @override
  late final GeneratedColumn<int> surahNumber = GeneratedColumn<int>(
    'surah_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahNumberMeta = const VerificationMeta(
    'ayahNumber',
  );
  @override
  late final GeneratedColumn<int> ayahNumber = GeneratedColumn<int>(
    'ayah_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    messageId,
    surahNumber,
    ayahNumber,
    content,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayah_reflections';
  @override
  VerificationContext validateIntegrity(
    Insertable<AyahReflection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('surah_number')) {
      context.handle(
        _surahNumberMeta,
        surahNumber.isAcceptableOrUnknown(
          data['surah_number']!,
          _surahNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_surahNumberMeta);
    }
    if (data.containsKey('ayah_number')) {
      context.handle(
        _ayahNumberMeta,
        ayahNumber.isAcceptableOrUnknown(data['ayah_number']!, _ayahNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahNumberMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AyahReflection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AyahReflection(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      surahNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah_number'],
      )!,
      ayahNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_number'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AyahReflectionsTable createAlias(String alias) {
    return $AyahReflectionsTable(attachedDatabase, alias);
  }
}

class AyahReflection extends DataClass implements Insertable<AyahReflection> {
  final int id;
  final String messageId;
  final int surahNumber;
  final int ayahNumber;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  const AyahReflection({
    required this.id,
    required this.messageId,
    required this.surahNumber,
    required this.ayahNumber,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['message_id'] = Variable<String>(messageId);
    map['surah_number'] = Variable<int>(surahNumber);
    map['ayah_number'] = Variable<int>(ayahNumber);
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AyahReflectionsCompanion toCompanion(bool nullToAbsent) {
    return AyahReflectionsCompanion(
      id: Value(id),
      messageId: Value(messageId),
      surahNumber: Value(surahNumber),
      ayahNumber: Value(ayahNumber),
      content: Value(content),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AyahReflection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AyahReflection(
      id: serializer.fromJson<int>(json['id']),
      messageId: serializer.fromJson<String>(json['messageId']),
      surahNumber: serializer.fromJson<int>(json['surahNumber']),
      ayahNumber: serializer.fromJson<int>(json['ayahNumber']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'messageId': serializer.toJson<String>(messageId),
      'surahNumber': serializer.toJson<int>(surahNumber),
      'ayahNumber': serializer.toJson<int>(ayahNumber),
      'content': serializer.toJson<String>(content),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AyahReflection copyWith({
    int? id,
    String? messageId,
    int? surahNumber,
    int? ayahNumber,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => AyahReflection(
    id: id ?? this.id,
    messageId: messageId ?? this.messageId,
    surahNumber: surahNumber ?? this.surahNumber,
    ayahNumber: ayahNumber ?? this.ayahNumber,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AyahReflection copyWithCompanion(AyahReflectionsCompanion data) {
    return AyahReflection(
      id: data.id.present ? data.id.value : this.id,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      surahNumber: data.surahNumber.present
          ? data.surahNumber.value
          : this.surahNumber,
      ayahNumber: data.ayahNumber.present
          ? data.ayahNumber.value
          : this.ayahNumber,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AyahReflection(')
          ..write('id: $id, ')
          ..write('messageId: $messageId, ')
          ..write('surahNumber: $surahNumber, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    messageId,
    surahNumber,
    ayahNumber,
    content,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AyahReflection &&
          other.id == this.id &&
          other.messageId == this.messageId &&
          other.surahNumber == this.surahNumber &&
          other.ayahNumber == this.ayahNumber &&
          other.content == this.content &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AyahReflectionsCompanion extends UpdateCompanion<AyahReflection> {
  final Value<int> id;
  final Value<String> messageId;
  final Value<int> surahNumber;
  final Value<int> ayahNumber;
  final Value<String> content;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const AyahReflectionsCompanion({
    this.id = const Value.absent(),
    this.messageId = const Value.absent(),
    this.surahNumber = const Value.absent(),
    this.ayahNumber = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AyahReflectionsCompanion.insert({
    this.id = const Value.absent(),
    required String messageId,
    required int surahNumber,
    required int ayahNumber,
    required String content,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : messageId = Value(messageId),
       surahNumber = Value(surahNumber),
       ayahNumber = Value(ayahNumber),
       content = Value(content),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AyahReflection> custom({
    Expression<int>? id,
    Expression<String>? messageId,
    Expression<int>? surahNumber,
    Expression<int>? ayahNumber,
    Expression<String>? content,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (messageId != null) 'message_id': messageId,
      if (surahNumber != null) 'surah_number': surahNumber,
      if (ayahNumber != null) 'ayah_number': ayahNumber,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AyahReflectionsCompanion copyWith({
    Value<int>? id,
    Value<String>? messageId,
    Value<int>? surahNumber,
    Value<int>? ayahNumber,
    Value<String>? content,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return AyahReflectionsCompanion(
      id: id ?? this.id,
      messageId: messageId ?? this.messageId,
      surahNumber: surahNumber ?? this.surahNumber,
      ayahNumber: ayahNumber ?? this.ayahNumber,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (surahNumber.present) {
      map['surah_number'] = Variable<int>(surahNumber.value);
    }
    if (ayahNumber.present) {
      map['ayah_number'] = Variable<int>(ayahNumber.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyahReflectionsCompanion(')
          ..write('id: $id, ')
          ..write('messageId: $messageId, ')
          ..write('surahNumber: $surahNumber, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AyahDailyActionsTable extends AyahDailyActions
    with TableInfo<$AyahDailyActionsTable, AyahDailyAction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AyahDailyActionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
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
  @override
  List<GeneratedColumn> get $columns => [messageId, dateKey, status, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayah_daily_actions';
  @override
  VerificationContext validateIntegrity(
    Insertable<AyahDailyAction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {messageId, dateKey};
  @override
  AyahDailyAction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AyahDailyAction(
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AyahDailyActionsTable createAlias(String alias) {
    return $AyahDailyActionsTable(attachedDatabase, alias);
  }
}

class AyahDailyAction extends DataClass implements Insertable<AyahDailyAction> {
  final String messageId;
  final String dateKey;
  final String status;
  final DateTime updatedAt;
  const AyahDailyAction({
    required this.messageId,
    required this.dateKey,
    required this.status,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['message_id'] = Variable<String>(messageId);
    map['date_key'] = Variable<String>(dateKey);
    map['status'] = Variable<String>(status);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AyahDailyActionsCompanion toCompanion(bool nullToAbsent) {
    return AyahDailyActionsCompanion(
      messageId: Value(messageId),
      dateKey: Value(dateKey),
      status: Value(status),
      updatedAt: Value(updatedAt),
    );
  }

  factory AyahDailyAction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AyahDailyAction(
      messageId: serializer.fromJson<String>(json['messageId']),
      dateKey: serializer.fromJson<String>(json['dateKey']),
      status: serializer.fromJson<String>(json['status']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'messageId': serializer.toJson<String>(messageId),
      'dateKey': serializer.toJson<String>(dateKey),
      'status': serializer.toJson<String>(status),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AyahDailyAction copyWith({
    String? messageId,
    String? dateKey,
    String? status,
    DateTime? updatedAt,
  }) => AyahDailyAction(
    messageId: messageId ?? this.messageId,
    dateKey: dateKey ?? this.dateKey,
    status: status ?? this.status,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AyahDailyAction copyWithCompanion(AyahDailyActionsCompanion data) {
    return AyahDailyAction(
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      status: data.status.present ? data.status.value : this.status,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AyahDailyAction(')
          ..write('messageId: $messageId, ')
          ..write('dateKey: $dateKey, ')
          ..write('status: $status, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(messageId, dateKey, status, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AyahDailyAction &&
          other.messageId == this.messageId &&
          other.dateKey == this.dateKey &&
          other.status == this.status &&
          other.updatedAt == this.updatedAt);
}

class AyahDailyActionsCompanion extends UpdateCompanion<AyahDailyAction> {
  final Value<String> messageId;
  final Value<String> dateKey;
  final Value<String> status;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AyahDailyActionsCompanion({
    this.messageId = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.status = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AyahDailyActionsCompanion.insert({
    required String messageId,
    required String dateKey,
    required String status,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : messageId = Value(messageId),
       dateKey = Value(dateKey),
       status = Value(status),
       updatedAt = Value(updatedAt);
  static Insertable<AyahDailyAction> custom({
    Expression<String>? messageId,
    Expression<String>? dateKey,
    Expression<String>? status,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (messageId != null) 'message_id': messageId,
      if (dateKey != null) 'date_key': dateKey,
      if (status != null) 'status': status,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AyahDailyActionsCompanion copyWith({
    Value<String>? messageId,
    Value<String>? dateKey,
    Value<String>? status,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AyahDailyActionsCompanion(
      messageId: messageId ?? this.messageId,
      dateKey: dateKey ?? this.dateKey,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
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
    return (StringBuffer('AyahDailyActionsCompanion(')
          ..write('messageId: $messageId, ')
          ..write('dateKey: $dateKey, ')
          ..write('status: $status, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AyahViewHistoryTable extends AyahViewHistory
    with TableInfo<$AyahViewHistoryTable, AyahViewHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AyahViewHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _surahNumberMeta = const VerificationMeta(
    'surahNumber',
  );
  @override
  late final GeneratedColumn<int> surahNumber = GeneratedColumn<int>(
    'surah_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahNumberMeta = const VerificationMeta(
    'ayahNumber',
  );
  @override
  late final GeneratedColumn<int> ayahNumber = GeneratedColumn<int>(
    'ayah_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _viewedAtMeta = const VerificationMeta(
    'viewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> viewedAt = GeneratedColumn<DateTime>(
    'viewed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('daily'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    messageId,
    surahNumber,
    ayahNumber,
    viewedAt,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayah_view_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<AyahViewHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('surah_number')) {
      context.handle(
        _surahNumberMeta,
        surahNumber.isAcceptableOrUnknown(
          data['surah_number']!,
          _surahNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_surahNumberMeta);
    }
    if (data.containsKey('ayah_number')) {
      context.handle(
        _ayahNumberMeta,
        ayahNumber.isAcceptableOrUnknown(data['ayah_number']!, _ayahNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahNumberMeta);
    }
    if (data.containsKey('viewed_at')) {
      context.handle(
        _viewedAtMeta,
        viewedAt.isAcceptableOrUnknown(data['viewed_at']!, _viewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_viewedAtMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AyahViewHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AyahViewHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      surahNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah_number'],
      )!,
      ayahNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_number'],
      )!,
      viewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}viewed_at'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $AyahViewHistoryTable createAlias(String alias) {
    return $AyahViewHistoryTable(attachedDatabase, alias);
  }
}

class AyahViewHistoryData extends DataClass
    implements Insertable<AyahViewHistoryData> {
  final int id;
  final String messageId;
  final int surahNumber;
  final int ayahNumber;
  final DateTime viewedAt;
  final String source;
  const AyahViewHistoryData({
    required this.id,
    required this.messageId,
    required this.surahNumber,
    required this.ayahNumber,
    required this.viewedAt,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['message_id'] = Variable<String>(messageId);
    map['surah_number'] = Variable<int>(surahNumber);
    map['ayah_number'] = Variable<int>(ayahNumber);
    map['viewed_at'] = Variable<DateTime>(viewedAt);
    map['source'] = Variable<String>(source);
    return map;
  }

  AyahViewHistoryCompanion toCompanion(bool nullToAbsent) {
    return AyahViewHistoryCompanion(
      id: Value(id),
      messageId: Value(messageId),
      surahNumber: Value(surahNumber),
      ayahNumber: Value(ayahNumber),
      viewedAt: Value(viewedAt),
      source: Value(source),
    );
  }

  factory AyahViewHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AyahViewHistoryData(
      id: serializer.fromJson<int>(json['id']),
      messageId: serializer.fromJson<String>(json['messageId']),
      surahNumber: serializer.fromJson<int>(json['surahNumber']),
      ayahNumber: serializer.fromJson<int>(json['ayahNumber']),
      viewedAt: serializer.fromJson<DateTime>(json['viewedAt']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'messageId': serializer.toJson<String>(messageId),
      'surahNumber': serializer.toJson<int>(surahNumber),
      'ayahNumber': serializer.toJson<int>(ayahNumber),
      'viewedAt': serializer.toJson<DateTime>(viewedAt),
      'source': serializer.toJson<String>(source),
    };
  }

  AyahViewHistoryData copyWith({
    int? id,
    String? messageId,
    int? surahNumber,
    int? ayahNumber,
    DateTime? viewedAt,
    String? source,
  }) => AyahViewHistoryData(
    id: id ?? this.id,
    messageId: messageId ?? this.messageId,
    surahNumber: surahNumber ?? this.surahNumber,
    ayahNumber: ayahNumber ?? this.ayahNumber,
    viewedAt: viewedAt ?? this.viewedAt,
    source: source ?? this.source,
  );
  AyahViewHistoryData copyWithCompanion(AyahViewHistoryCompanion data) {
    return AyahViewHistoryData(
      id: data.id.present ? data.id.value : this.id,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      surahNumber: data.surahNumber.present
          ? data.surahNumber.value
          : this.surahNumber,
      ayahNumber: data.ayahNumber.present
          ? data.ayahNumber.value
          : this.ayahNumber,
      viewedAt: data.viewedAt.present ? data.viewedAt.value : this.viewedAt,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AyahViewHistoryData(')
          ..write('id: $id, ')
          ..write('messageId: $messageId, ')
          ..write('surahNumber: $surahNumber, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('viewedAt: $viewedAt, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, messageId, surahNumber, ayahNumber, viewedAt, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AyahViewHistoryData &&
          other.id == this.id &&
          other.messageId == this.messageId &&
          other.surahNumber == this.surahNumber &&
          other.ayahNumber == this.ayahNumber &&
          other.viewedAt == this.viewedAt &&
          other.source == this.source);
}

class AyahViewHistoryCompanion extends UpdateCompanion<AyahViewHistoryData> {
  final Value<int> id;
  final Value<String> messageId;
  final Value<int> surahNumber;
  final Value<int> ayahNumber;
  final Value<DateTime> viewedAt;
  final Value<String> source;
  const AyahViewHistoryCompanion({
    this.id = const Value.absent(),
    this.messageId = const Value.absent(),
    this.surahNumber = const Value.absent(),
    this.ayahNumber = const Value.absent(),
    this.viewedAt = const Value.absent(),
    this.source = const Value.absent(),
  });
  AyahViewHistoryCompanion.insert({
    this.id = const Value.absent(),
    required String messageId,
    required int surahNumber,
    required int ayahNumber,
    required DateTime viewedAt,
    this.source = const Value.absent(),
  }) : messageId = Value(messageId),
       surahNumber = Value(surahNumber),
       ayahNumber = Value(ayahNumber),
       viewedAt = Value(viewedAt);
  static Insertable<AyahViewHistoryData> custom({
    Expression<int>? id,
    Expression<String>? messageId,
    Expression<int>? surahNumber,
    Expression<int>? ayahNumber,
    Expression<DateTime>? viewedAt,
    Expression<String>? source,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (messageId != null) 'message_id': messageId,
      if (surahNumber != null) 'surah_number': surahNumber,
      if (ayahNumber != null) 'ayah_number': ayahNumber,
      if (viewedAt != null) 'viewed_at': viewedAt,
      if (source != null) 'source': source,
    });
  }

  AyahViewHistoryCompanion copyWith({
    Value<int>? id,
    Value<String>? messageId,
    Value<int>? surahNumber,
    Value<int>? ayahNumber,
    Value<DateTime>? viewedAt,
    Value<String>? source,
  }) {
    return AyahViewHistoryCompanion(
      id: id ?? this.id,
      messageId: messageId ?? this.messageId,
      surahNumber: surahNumber ?? this.surahNumber,
      ayahNumber: ayahNumber ?? this.ayahNumber,
      viewedAt: viewedAt ?? this.viewedAt,
      source: source ?? this.source,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (surahNumber.present) {
      map['surah_number'] = Variable<int>(surahNumber.value);
    }
    if (ayahNumber.present) {
      map['ayah_number'] = Variable<int>(ayahNumber.value);
    }
    if (viewedAt.present) {
      map['viewed_at'] = Variable<DateTime>(viewedAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyahViewHistoryCompanion(')
          ..write('id: $id, ')
          ..write('messageId: $messageId, ')
          ..write('surahNumber: $surahNumber, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('viewedAt: $viewedAt, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }
}

class $HifzHeartSurahsTable extends HifzHeartSurahs
    with TableInfo<$HifzHeartSurahsTable, HifzHeartSurah> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HifzHeartSurahsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _surahNumberMeta = const VerificationMeta(
    'surahNumber',
  );
  @override
  late final GeneratedColumn<int> surahNumber = GeneratedColumn<int>(
    'surah_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isMemorizedMeta = const VerificationMeta(
    'isMemorized',
  );
  @override
  late final GeneratedColumn<bool> isMemorized = GeneratedColumn<bool>(
    'is_memorized',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_memorized" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('#F2C6D0'),
  );
  static const VerificationMeta _memorizedAtMeta = const VerificationMeta(
    'memorizedAt',
  );
  @override
  late final GeneratedColumn<DateTime> memorizedAt = GeneratedColumn<DateTime>(
    'memorized_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    surahNumber,
    isMemorized,
    colorHex,
    memorizedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hifz_heart_surahs';
  @override
  VerificationContext validateIntegrity(
    Insertable<HifzHeartSurah> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('surah_number')) {
      context.handle(
        _surahNumberMeta,
        surahNumber.isAcceptableOrUnknown(
          data['surah_number']!,
          _surahNumberMeta,
        ),
      );
    }
    if (data.containsKey('is_memorized')) {
      context.handle(
        _isMemorizedMeta,
        isMemorized.isAcceptableOrUnknown(
          data['is_memorized']!,
          _isMemorizedMeta,
        ),
      );
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    }
    if (data.containsKey('memorized_at')) {
      context.handle(
        _memorizedAtMeta,
        memorizedAt.isAcceptableOrUnknown(
          data['memorized_at']!,
          _memorizedAtMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {surahNumber};
  @override
  HifzHeartSurah map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HifzHeartSurah(
      surahNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah_number'],
      )!,
      isMemorized: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_memorized'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_hex'],
      )!,
      memorizedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}memorized_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $HifzHeartSurahsTable createAlias(String alias) {
    return $HifzHeartSurahsTable(attachedDatabase, alias);
  }
}

class HifzHeartSurah extends DataClass implements Insertable<HifzHeartSurah> {
  final int surahNumber;
  final bool isMemorized;
  final String colorHex;
  final DateTime? memorizedAt;
  final DateTime updatedAt;
  const HifzHeartSurah({
    required this.surahNumber,
    required this.isMemorized,
    required this.colorHex,
    this.memorizedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['surah_number'] = Variable<int>(surahNumber);
    map['is_memorized'] = Variable<bool>(isMemorized);
    map['color_hex'] = Variable<String>(colorHex);
    if (!nullToAbsent || memorizedAt != null) {
      map['memorized_at'] = Variable<DateTime>(memorizedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  HifzHeartSurahsCompanion toCompanion(bool nullToAbsent) {
    return HifzHeartSurahsCompanion(
      surahNumber: Value(surahNumber),
      isMemorized: Value(isMemorized),
      colorHex: Value(colorHex),
      memorizedAt: memorizedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(memorizedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory HifzHeartSurah.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HifzHeartSurah(
      surahNumber: serializer.fromJson<int>(json['surahNumber']),
      isMemorized: serializer.fromJson<bool>(json['isMemorized']),
      colorHex: serializer.fromJson<String>(json['colorHex']),
      memorizedAt: serializer.fromJson<DateTime?>(json['memorizedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'surahNumber': serializer.toJson<int>(surahNumber),
      'isMemorized': serializer.toJson<bool>(isMemorized),
      'colorHex': serializer.toJson<String>(colorHex),
      'memorizedAt': serializer.toJson<DateTime?>(memorizedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  HifzHeartSurah copyWith({
    int? surahNumber,
    bool? isMemorized,
    String? colorHex,
    Value<DateTime?> memorizedAt = const Value.absent(),
    DateTime? updatedAt,
  }) => HifzHeartSurah(
    surahNumber: surahNumber ?? this.surahNumber,
    isMemorized: isMemorized ?? this.isMemorized,
    colorHex: colorHex ?? this.colorHex,
    memorizedAt: memorizedAt.present ? memorizedAt.value : this.memorizedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  HifzHeartSurah copyWithCompanion(HifzHeartSurahsCompanion data) {
    return HifzHeartSurah(
      surahNumber: data.surahNumber.present
          ? data.surahNumber.value
          : this.surahNumber,
      isMemorized: data.isMemorized.present
          ? data.isMemorized.value
          : this.isMemorized,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      memorizedAt: data.memorizedAt.present
          ? data.memorizedAt.value
          : this.memorizedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HifzHeartSurah(')
          ..write('surahNumber: $surahNumber, ')
          ..write('isMemorized: $isMemorized, ')
          ..write('colorHex: $colorHex, ')
          ..write('memorizedAt: $memorizedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(surahNumber, isMemorized, colorHex, memorizedAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HifzHeartSurah &&
          other.surahNumber == this.surahNumber &&
          other.isMemorized == this.isMemorized &&
          other.colorHex == this.colorHex &&
          other.memorizedAt == this.memorizedAt &&
          other.updatedAt == this.updatedAt);
}

class HifzHeartSurahsCompanion extends UpdateCompanion<HifzHeartSurah> {
  final Value<int> surahNumber;
  final Value<bool> isMemorized;
  final Value<String> colorHex;
  final Value<DateTime?> memorizedAt;
  final Value<DateTime> updatedAt;
  const HifzHeartSurahsCompanion({
    this.surahNumber = const Value.absent(),
    this.isMemorized = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.memorizedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  HifzHeartSurahsCompanion.insert({
    this.surahNumber = const Value.absent(),
    this.isMemorized = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.memorizedAt = const Value.absent(),
    required DateTime updatedAt,
  }) : updatedAt = Value(updatedAt);
  static Insertable<HifzHeartSurah> custom({
    Expression<int>? surahNumber,
    Expression<bool>? isMemorized,
    Expression<String>? colorHex,
    Expression<DateTime>? memorizedAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (surahNumber != null) 'surah_number': surahNumber,
      if (isMemorized != null) 'is_memorized': isMemorized,
      if (colorHex != null) 'color_hex': colorHex,
      if (memorizedAt != null) 'memorized_at': memorizedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  HifzHeartSurahsCompanion copyWith({
    Value<int>? surahNumber,
    Value<bool>? isMemorized,
    Value<String>? colorHex,
    Value<DateTime?>? memorizedAt,
    Value<DateTime>? updatedAt,
  }) {
    return HifzHeartSurahsCompanion(
      surahNumber: surahNumber ?? this.surahNumber,
      isMemorized: isMemorized ?? this.isMemorized,
      colorHex: colorHex ?? this.colorHex,
      memorizedAt: memorizedAt ?? this.memorizedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (surahNumber.present) {
      map['surah_number'] = Variable<int>(surahNumber.value);
    }
    if (isMemorized.present) {
      map['is_memorized'] = Variable<bool>(isMemorized.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<String>(colorHex.value);
    }
    if (memorizedAt.present) {
      map['memorized_at'] = Variable<DateTime>(memorizedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HifzHeartSurahsCompanion(')
          ..write('surahNumber: $surahNumber, ')
          ..write('isMemorized: $isMemorized, ')
          ..write('colorHex: $colorHex, ')
          ..write('memorizedAt: $memorizedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$QuranDatabase extends GeneratedDatabase {
  _$QuranDatabase(QueryExecutor e) : super(e);
  $QuranDatabaseManager get managers => $QuranDatabaseManager(this);
  late final $ChaptersTable chapters = $ChaptersTable(this);
  late final $VersesTable verses = $VersesTable(this);
  late final $TranslationsTable translations = $TranslationsTable(this);
  late final $WordTranslationsTable wordTranslations = $WordTranslationsTable(
    this,
  );
  late final $TafsirsTable tafsirs = $TafsirsTable(this);
  late final $RecitersTable reciters = $RecitersTable(this);
  late final $RecitationsTable recitations = $RecitationsTable(this);
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $WirdLogsTable wirdLogs = $WirdLogsTable(this);
  late final $ReadingProgressTable readingProgress = $ReadingProgressTable(
    this,
  );
  late final $DownloadsTable downloads = $DownloadsTable(this);
  late final $SyncStateTable syncState = $SyncStateTable(this);
  late final $QuranResourcesCatalogTable quranResourcesCatalog =
      $QuranResourcesCatalogTable(this);
  late final $AyahReflectionsTable ayahReflections = $AyahReflectionsTable(
    this,
  );
  late final $AyahDailyActionsTable ayahDailyActions = $AyahDailyActionsTable(
    this,
  );
  late final $AyahViewHistoryTable ayahViewHistory = $AyahViewHistoryTable(
    this,
  );
  late final $HifzHeartSurahsTable hifzHeartSurahs = $HifzHeartSurahsTable(
    this,
  );
  late final Index idxVersesChapter = Index(
    'idx_verses_chapter',
    'CREATE INDEX idx_verses_chapter ON verses (chapter_id, verse_number)',
  );
  late final Index idxVersesPage = Index(
    'idx_verses_page',
    'CREATE INDEX idx_verses_page ON verses (page_number)',
  );
  late final Index idxVersesJuz = Index(
    'idx_verses_juz',
    'CREATE INDEX idx_verses_juz ON verses (juz_number)',
  );
  late final Index idxVersesSearchAr = Index(
    'idx_verses_search_ar',
    'CREATE INDEX idx_verses_search_ar ON verses (search_text_ar)',
  );
  late final Index idxTranslationsVerseResource = Index(
    'idx_translations_verse_resource',
    'CREATE INDEX idx_translations_verse_resource ON translations (verse_key, resource_id)',
  );
  late final Index idxTranslationsSearch = Index(
    'idx_translations_search',
    'CREATE INDEX idx_translations_search ON translations (search_text)',
  );
  late final Index idxWordTranslationsVerseResource = Index(
    'idx_word_translations_verse_resource',
    'CREATE INDEX idx_word_translations_verse_resource ON word_translations (verse_key, resource_id, position)',
  );
  late final Index idxTafsirsVerseResource = Index(
    'idx_tafsirs_verse_resource',
    'CREATE INDEX idx_tafsirs_verse_resource ON tafsirs (verse_key, resource_id)',
  );
  late final Index idxRecitationsReciterChapter = Index(
    'idx_recitations_reciter_chapter',
    'CREATE INDEX idx_recitations_reciter_chapter ON recitations (reciter_id, chapter_id, is_chapter_level)',
  );
  late final Index idxRecitationsVerse = Index(
    'idx_recitations_verse',
    'CREATE INDEX idx_recitations_verse ON recitations (reciter_id, verse_key)',
  );
  late final Index idxDownloadsLookup = Index(
    'idx_downloads_lookup',
    'CREATE INDEX idx_downloads_lookup ON downloads (reciter_id, chapter_id)',
  );
  late final Index idxAyahReflectionsMessage = Index(
    'idx_ayah_reflections_message',
    'CREATE INDEX idx_ayah_reflections_message ON ayah_reflections (message_id)',
  );
  late final Index idxAyahReflectionsUpdated = Index(
    'idx_ayah_reflections_updated',
    'CREATE INDEX idx_ayah_reflections_updated ON ayah_reflections (updated_at)',
  );
  late final Index idxAyahActionsDate = Index(
    'idx_ayah_actions_date',
    'CREATE INDEX idx_ayah_actions_date ON ayah_daily_actions (date_key)',
  );
  late final Index idxAyahHistoryMessage = Index(
    'idx_ayah_history_message',
    'CREATE INDEX idx_ayah_history_message ON ayah_view_history (message_id)',
  );
  late final Index idxAyahHistoryViewed = Index(
    'idx_ayah_history_viewed',
    'CREATE INDEX idx_ayah_history_viewed ON ayah_view_history (viewed_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    chapters,
    verses,
    translations,
    wordTranslations,
    tafsirs,
    reciters,
    recitations,
    bookmarks,
    wirdLogs,
    readingProgress,
    downloads,
    syncState,
    quranResourcesCatalog,
    ayahReflections,
    ayahDailyActions,
    ayahViewHistory,
    hifzHeartSurahs,
    idxVersesChapter,
    idxVersesPage,
    idxVersesJuz,
    idxVersesSearchAr,
    idxTranslationsVerseResource,
    idxTranslationsSearch,
    idxWordTranslationsVerseResource,
    idxTafsirsVerseResource,
    idxRecitationsReciterChapter,
    idxRecitationsVerse,
    idxDownloadsLookup,
    idxAyahReflectionsMessage,
    idxAyahReflectionsUpdated,
    idxAyahActionsDate,
    idxAyahHistoryMessage,
    idxAyahHistoryViewed,
  ];
}

typedef $$ChaptersTableCreateCompanionBuilder =
    ChaptersCompanion Function({
      Value<int> id,
      required String nameArabic,
      required String nameSimple,
      required String nameComplex,
      Value<String?> nameFrench,
      required String revelationPlace,
      Value<int> revelationOrder,
      required int versesCount,
      required int chapterOrder,
      Value<bool> bismillahPre,
    });
typedef $$ChaptersTableUpdateCompanionBuilder =
    ChaptersCompanion Function({
      Value<int> id,
      Value<String> nameArabic,
      Value<String> nameSimple,
      Value<String> nameComplex,
      Value<String?> nameFrench,
      Value<String> revelationPlace,
      Value<int> revelationOrder,
      Value<int> versesCount,
      Value<int> chapterOrder,
      Value<bool> bismillahPre,
    });

class $$ChaptersTableFilterComposer
    extends Composer<_$QuranDatabase, $ChaptersTable> {
  $$ChaptersTableFilterComposer({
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

  ColumnFilters<String> get nameArabic => $composableBuilder(
    column: $table.nameArabic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameSimple => $composableBuilder(
    column: $table.nameSimple,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameComplex => $composableBuilder(
    column: $table.nameComplex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameFrench => $composableBuilder(
    column: $table.nameFrench,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revelationPlace => $composableBuilder(
    column: $table.revelationPlace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revelationOrder => $composableBuilder(
    column: $table.revelationOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get versesCount => $composableBuilder(
    column: $table.versesCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterOrder => $composableBuilder(
    column: $table.chapterOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get bismillahPre => $composableBuilder(
    column: $table.bismillahPre,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChaptersTableOrderingComposer
    extends Composer<_$QuranDatabase, $ChaptersTable> {
  $$ChaptersTableOrderingComposer({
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

  ColumnOrderings<String> get nameArabic => $composableBuilder(
    column: $table.nameArabic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameSimple => $composableBuilder(
    column: $table.nameSimple,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameComplex => $composableBuilder(
    column: $table.nameComplex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameFrench => $composableBuilder(
    column: $table.nameFrench,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revelationPlace => $composableBuilder(
    column: $table.revelationPlace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revelationOrder => $composableBuilder(
    column: $table.revelationOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get versesCount => $composableBuilder(
    column: $table.versesCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterOrder => $composableBuilder(
    column: $table.chapterOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get bismillahPre => $composableBuilder(
    column: $table.bismillahPre,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChaptersTableAnnotationComposer
    extends Composer<_$QuranDatabase, $ChaptersTable> {
  $$ChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nameArabic => $composableBuilder(
    column: $table.nameArabic,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameSimple => $composableBuilder(
    column: $table.nameSimple,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameComplex => $composableBuilder(
    column: $table.nameComplex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameFrench => $composableBuilder(
    column: $table.nameFrench,
    builder: (column) => column,
  );

  GeneratedColumn<String> get revelationPlace => $composableBuilder(
    column: $table.revelationPlace,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revelationOrder => $composableBuilder(
    column: $table.revelationOrder,
    builder: (column) => column,
  );

  GeneratedColumn<int> get versesCount => $composableBuilder(
    column: $table.versesCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get chapterOrder => $composableBuilder(
    column: $table.chapterOrder,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get bismillahPre => $composableBuilder(
    column: $table.bismillahPre,
    builder: (column) => column,
  );
}

class $$ChaptersTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $ChaptersTable,
          Chapter,
          $$ChaptersTableFilterComposer,
          $$ChaptersTableOrderingComposer,
          $$ChaptersTableAnnotationComposer,
          $$ChaptersTableCreateCompanionBuilder,
          $$ChaptersTableUpdateCompanionBuilder,
          (Chapter, BaseReferences<_$QuranDatabase, $ChaptersTable, Chapter>),
          Chapter,
          PrefetchHooks Function()
        > {
  $$ChaptersTableTableManager(_$QuranDatabase db, $ChaptersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChaptersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nameArabic = const Value.absent(),
                Value<String> nameSimple = const Value.absent(),
                Value<String> nameComplex = const Value.absent(),
                Value<String?> nameFrench = const Value.absent(),
                Value<String> revelationPlace = const Value.absent(),
                Value<int> revelationOrder = const Value.absent(),
                Value<int> versesCount = const Value.absent(),
                Value<int> chapterOrder = const Value.absent(),
                Value<bool> bismillahPre = const Value.absent(),
              }) => ChaptersCompanion(
                id: id,
                nameArabic: nameArabic,
                nameSimple: nameSimple,
                nameComplex: nameComplex,
                nameFrench: nameFrench,
                revelationPlace: revelationPlace,
                revelationOrder: revelationOrder,
                versesCount: versesCount,
                chapterOrder: chapterOrder,
                bismillahPre: bismillahPre,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nameArabic,
                required String nameSimple,
                required String nameComplex,
                Value<String?> nameFrench = const Value.absent(),
                required String revelationPlace,
                Value<int> revelationOrder = const Value.absent(),
                required int versesCount,
                required int chapterOrder,
                Value<bool> bismillahPre = const Value.absent(),
              }) => ChaptersCompanion.insert(
                id: id,
                nameArabic: nameArabic,
                nameSimple: nameSimple,
                nameComplex: nameComplex,
                nameFrench: nameFrench,
                revelationPlace: revelationPlace,
                revelationOrder: revelationOrder,
                versesCount: versesCount,
                chapterOrder: chapterOrder,
                bismillahPre: bismillahPre,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChaptersTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $ChaptersTable,
      Chapter,
      $$ChaptersTableFilterComposer,
      $$ChaptersTableOrderingComposer,
      $$ChaptersTableAnnotationComposer,
      $$ChaptersTableCreateCompanionBuilder,
      $$ChaptersTableUpdateCompanionBuilder,
      (Chapter, BaseReferences<_$QuranDatabase, $ChaptersTable, Chapter>),
      Chapter,
      PrefetchHooks Function()
    >;
typedef $$VersesTableCreateCompanionBuilder =
    VersesCompanion Function({
      Value<int> id,
      required String verseKey,
      required int chapterId,
      required int verseNumber,
      required String textUthmani,
      Value<String?> textTajweed,
      Value<int> juzNumber,
      Value<int> hizbNumber,
      Value<int> rubElHizbNumber,
      Value<int> pageNumber,
      Value<String> searchTextAr,
    });
typedef $$VersesTableUpdateCompanionBuilder =
    VersesCompanion Function({
      Value<int> id,
      Value<String> verseKey,
      Value<int> chapterId,
      Value<int> verseNumber,
      Value<String> textUthmani,
      Value<String?> textTajweed,
      Value<int> juzNumber,
      Value<int> hizbNumber,
      Value<int> rubElHizbNumber,
      Value<int> pageNumber,
      Value<String> searchTextAr,
    });

class $$VersesTableFilterComposer
    extends Composer<_$QuranDatabase, $VersesTable> {
  $$VersesTableFilterComposer({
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

  ColumnFilters<String> get verseKey => $composableBuilder(
    column: $table.verseKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get verseNumber => $composableBuilder(
    column: $table.verseNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textUthmani => $composableBuilder(
    column: $table.textUthmani,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textTajweed => $composableBuilder(
    column: $table.textTajweed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get juzNumber => $composableBuilder(
    column: $table.juzNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hizbNumber => $composableBuilder(
    column: $table.hizbNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rubElHizbNumber => $composableBuilder(
    column: $table.rubElHizbNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchTextAr => $composableBuilder(
    column: $table.searchTextAr,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VersesTableOrderingComposer
    extends Composer<_$QuranDatabase, $VersesTable> {
  $$VersesTableOrderingComposer({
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

  ColumnOrderings<String> get verseKey => $composableBuilder(
    column: $table.verseKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get verseNumber => $composableBuilder(
    column: $table.verseNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textUthmani => $composableBuilder(
    column: $table.textUthmani,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textTajweed => $composableBuilder(
    column: $table.textTajweed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get juzNumber => $composableBuilder(
    column: $table.juzNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hizbNumber => $composableBuilder(
    column: $table.hizbNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rubElHizbNumber => $composableBuilder(
    column: $table.rubElHizbNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchTextAr => $composableBuilder(
    column: $table.searchTextAr,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VersesTableAnnotationComposer
    extends Composer<_$QuranDatabase, $VersesTable> {
  $$VersesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get verseKey =>
      $composableBuilder(column: $table.verseKey, builder: (column) => column);

  GeneratedColumn<int> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<int> get verseNumber => $composableBuilder(
    column: $table.verseNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textUthmani => $composableBuilder(
    column: $table.textUthmani,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textTajweed => $composableBuilder(
    column: $table.textTajweed,
    builder: (column) => column,
  );

  GeneratedColumn<int> get juzNumber =>
      $composableBuilder(column: $table.juzNumber, builder: (column) => column);

  GeneratedColumn<int> get hizbNumber => $composableBuilder(
    column: $table.hizbNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rubElHizbNumber => $composableBuilder(
    column: $table.rubElHizbNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get searchTextAr => $composableBuilder(
    column: $table.searchTextAr,
    builder: (column) => column,
  );
}

class $$VersesTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $VersesTable,
          Verse,
          $$VersesTableFilterComposer,
          $$VersesTableOrderingComposer,
          $$VersesTableAnnotationComposer,
          $$VersesTableCreateCompanionBuilder,
          $$VersesTableUpdateCompanionBuilder,
          (Verse, BaseReferences<_$QuranDatabase, $VersesTable, Verse>),
          Verse,
          PrefetchHooks Function()
        > {
  $$VersesTableTableManager(_$QuranDatabase db, $VersesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VersesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VersesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VersesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> verseKey = const Value.absent(),
                Value<int> chapterId = const Value.absent(),
                Value<int> verseNumber = const Value.absent(),
                Value<String> textUthmani = const Value.absent(),
                Value<String?> textTajweed = const Value.absent(),
                Value<int> juzNumber = const Value.absent(),
                Value<int> hizbNumber = const Value.absent(),
                Value<int> rubElHizbNumber = const Value.absent(),
                Value<int> pageNumber = const Value.absent(),
                Value<String> searchTextAr = const Value.absent(),
              }) => VersesCompanion(
                id: id,
                verseKey: verseKey,
                chapterId: chapterId,
                verseNumber: verseNumber,
                textUthmani: textUthmani,
                textTajweed: textTajweed,
                juzNumber: juzNumber,
                hizbNumber: hizbNumber,
                rubElHizbNumber: rubElHizbNumber,
                pageNumber: pageNumber,
                searchTextAr: searchTextAr,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String verseKey,
                required int chapterId,
                required int verseNumber,
                required String textUthmani,
                Value<String?> textTajweed = const Value.absent(),
                Value<int> juzNumber = const Value.absent(),
                Value<int> hizbNumber = const Value.absent(),
                Value<int> rubElHizbNumber = const Value.absent(),
                Value<int> pageNumber = const Value.absent(),
                Value<String> searchTextAr = const Value.absent(),
              }) => VersesCompanion.insert(
                id: id,
                verseKey: verseKey,
                chapterId: chapterId,
                verseNumber: verseNumber,
                textUthmani: textUthmani,
                textTajweed: textTajweed,
                juzNumber: juzNumber,
                hizbNumber: hizbNumber,
                rubElHizbNumber: rubElHizbNumber,
                pageNumber: pageNumber,
                searchTextAr: searchTextAr,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VersesTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $VersesTable,
      Verse,
      $$VersesTableFilterComposer,
      $$VersesTableOrderingComposer,
      $$VersesTableAnnotationComposer,
      $$VersesTableCreateCompanionBuilder,
      $$VersesTableUpdateCompanionBuilder,
      (Verse, BaseReferences<_$QuranDatabase, $VersesTable, Verse>),
      Verse,
      PrefetchHooks Function()
    >;
typedef $$TranslationsTableCreateCompanionBuilder =
    TranslationsCompanion Function({
      Value<int> id,
      required String verseKey,
      required int resourceId,
      required String language,
      required String content,
      Value<String?> resourceName,
      Value<String> searchText,
    });
typedef $$TranslationsTableUpdateCompanionBuilder =
    TranslationsCompanion Function({
      Value<int> id,
      Value<String> verseKey,
      Value<int> resourceId,
      Value<String> language,
      Value<String> content,
      Value<String?> resourceName,
      Value<String> searchText,
    });

class $$TranslationsTableFilterComposer
    extends Composer<_$QuranDatabase, $TranslationsTable> {
  $$TranslationsTableFilterComposer({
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

  ColumnFilters<String> get verseKey => $composableBuilder(
    column: $table.verseKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resourceId => $composableBuilder(
    column: $table.resourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resourceName => $composableBuilder(
    column: $table.resourceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TranslationsTableOrderingComposer
    extends Composer<_$QuranDatabase, $TranslationsTable> {
  $$TranslationsTableOrderingComposer({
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

  ColumnOrderings<String> get verseKey => $composableBuilder(
    column: $table.verseKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resourceId => $composableBuilder(
    column: $table.resourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resourceName => $composableBuilder(
    column: $table.resourceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TranslationsTableAnnotationComposer
    extends Composer<_$QuranDatabase, $TranslationsTable> {
  $$TranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get verseKey =>
      $composableBuilder(column: $table.verseKey, builder: (column) => column);

  GeneratedColumn<int> get resourceId => $composableBuilder(
    column: $table.resourceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get resourceName => $composableBuilder(
    column: $table.resourceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => column,
  );
}

class $$TranslationsTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $TranslationsTable,
          Translation,
          $$TranslationsTableFilterComposer,
          $$TranslationsTableOrderingComposer,
          $$TranslationsTableAnnotationComposer,
          $$TranslationsTableCreateCompanionBuilder,
          $$TranslationsTableUpdateCompanionBuilder,
          (
            Translation,
            BaseReferences<_$QuranDatabase, $TranslationsTable, Translation>,
          ),
          Translation,
          PrefetchHooks Function()
        > {
  $$TranslationsTableTableManager(_$QuranDatabase db, $TranslationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TranslationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TranslationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TranslationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> verseKey = const Value.absent(),
                Value<int> resourceId = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> resourceName = const Value.absent(),
                Value<String> searchText = const Value.absent(),
              }) => TranslationsCompanion(
                id: id,
                verseKey: verseKey,
                resourceId: resourceId,
                language: language,
                content: content,
                resourceName: resourceName,
                searchText: searchText,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String verseKey,
                required int resourceId,
                required String language,
                required String content,
                Value<String?> resourceName = const Value.absent(),
                Value<String> searchText = const Value.absent(),
              }) => TranslationsCompanion.insert(
                id: id,
                verseKey: verseKey,
                resourceId: resourceId,
                language: language,
                content: content,
                resourceName: resourceName,
                searchText: searchText,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $TranslationsTable,
      Translation,
      $$TranslationsTableFilterComposer,
      $$TranslationsTableOrderingComposer,
      $$TranslationsTableAnnotationComposer,
      $$TranslationsTableCreateCompanionBuilder,
      $$TranslationsTableUpdateCompanionBuilder,
      (
        Translation,
        BaseReferences<_$QuranDatabase, $TranslationsTable, Translation>,
      ),
      Translation,
      PrefetchHooks Function()
    >;
typedef $$WordTranslationsTableCreateCompanionBuilder =
    WordTranslationsCompanion Function({
      Value<int> id,
      required String verseKey,
      required int wordId,
      required int resourceId,
      required int position,
      required String textUthmani,
      Value<String?> translationText,
      Value<String?> transliteration,
      Value<String> charTypeName,
      Value<String?> audioUrl,
    });
typedef $$WordTranslationsTableUpdateCompanionBuilder =
    WordTranslationsCompanion Function({
      Value<int> id,
      Value<String> verseKey,
      Value<int> wordId,
      Value<int> resourceId,
      Value<int> position,
      Value<String> textUthmani,
      Value<String?> translationText,
      Value<String?> transliteration,
      Value<String> charTypeName,
      Value<String?> audioUrl,
    });

class $$WordTranslationsTableFilterComposer
    extends Composer<_$QuranDatabase, $WordTranslationsTable> {
  $$WordTranslationsTableFilterComposer({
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

  ColumnFilters<String> get verseKey => $composableBuilder(
    column: $table.verseKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resourceId => $composableBuilder(
    column: $table.resourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textUthmani => $composableBuilder(
    column: $table.textUthmani,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translationText => $composableBuilder(
    column: $table.translationText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transliteration => $composableBuilder(
    column: $table.transliteration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get charTypeName => $composableBuilder(
    column: $table.charTypeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioUrl => $composableBuilder(
    column: $table.audioUrl,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WordTranslationsTableOrderingComposer
    extends Composer<_$QuranDatabase, $WordTranslationsTable> {
  $$WordTranslationsTableOrderingComposer({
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

  ColumnOrderings<String> get verseKey => $composableBuilder(
    column: $table.verseKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resourceId => $composableBuilder(
    column: $table.resourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textUthmani => $composableBuilder(
    column: $table.textUthmani,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translationText => $composableBuilder(
    column: $table.translationText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transliteration => $composableBuilder(
    column: $table.transliteration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get charTypeName => $composableBuilder(
    column: $table.charTypeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioUrl => $composableBuilder(
    column: $table.audioUrl,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WordTranslationsTableAnnotationComposer
    extends Composer<_$QuranDatabase, $WordTranslationsTable> {
  $$WordTranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get verseKey =>
      $composableBuilder(column: $table.verseKey, builder: (column) => column);

  GeneratedColumn<int> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => column);

  GeneratedColumn<int> get resourceId => $composableBuilder(
    column: $table.resourceId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get textUthmani => $composableBuilder(
    column: $table.textUthmani,
    builder: (column) => column,
  );

  GeneratedColumn<String> get translationText => $composableBuilder(
    column: $table.translationText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get transliteration => $composableBuilder(
    column: $table.transliteration,
    builder: (column) => column,
  );

  GeneratedColumn<String> get charTypeName => $composableBuilder(
    column: $table.charTypeName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioUrl =>
      $composableBuilder(column: $table.audioUrl, builder: (column) => column);
}

class $$WordTranslationsTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $WordTranslationsTable,
          WordTranslation,
          $$WordTranslationsTableFilterComposer,
          $$WordTranslationsTableOrderingComposer,
          $$WordTranslationsTableAnnotationComposer,
          $$WordTranslationsTableCreateCompanionBuilder,
          $$WordTranslationsTableUpdateCompanionBuilder,
          (
            WordTranslation,
            BaseReferences<
              _$QuranDatabase,
              $WordTranslationsTable,
              WordTranslation
            >,
          ),
          WordTranslation,
          PrefetchHooks Function()
        > {
  $$WordTranslationsTableTableManager(
    _$QuranDatabase db,
    $WordTranslationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordTranslationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordTranslationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordTranslationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> verseKey = const Value.absent(),
                Value<int> wordId = const Value.absent(),
                Value<int> resourceId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> textUthmani = const Value.absent(),
                Value<String?> translationText = const Value.absent(),
                Value<String?> transliteration = const Value.absent(),
                Value<String> charTypeName = const Value.absent(),
                Value<String?> audioUrl = const Value.absent(),
              }) => WordTranslationsCompanion(
                id: id,
                verseKey: verseKey,
                wordId: wordId,
                resourceId: resourceId,
                position: position,
                textUthmani: textUthmani,
                translationText: translationText,
                transliteration: transliteration,
                charTypeName: charTypeName,
                audioUrl: audioUrl,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String verseKey,
                required int wordId,
                required int resourceId,
                required int position,
                required String textUthmani,
                Value<String?> translationText = const Value.absent(),
                Value<String?> transliteration = const Value.absent(),
                Value<String> charTypeName = const Value.absent(),
                Value<String?> audioUrl = const Value.absent(),
              }) => WordTranslationsCompanion.insert(
                id: id,
                verseKey: verseKey,
                wordId: wordId,
                resourceId: resourceId,
                position: position,
                textUthmani: textUthmani,
                translationText: translationText,
                transliteration: transliteration,
                charTypeName: charTypeName,
                audioUrl: audioUrl,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WordTranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $WordTranslationsTable,
      WordTranslation,
      $$WordTranslationsTableFilterComposer,
      $$WordTranslationsTableOrderingComposer,
      $$WordTranslationsTableAnnotationComposer,
      $$WordTranslationsTableCreateCompanionBuilder,
      $$WordTranslationsTableUpdateCompanionBuilder,
      (
        WordTranslation,
        BaseReferences<
          _$QuranDatabase,
          $WordTranslationsTable,
          WordTranslation
        >,
      ),
      WordTranslation,
      PrefetchHooks Function()
    >;
typedef $$TafsirsTableCreateCompanionBuilder =
    TafsirsCompanion Function({
      Value<int> id,
      required String verseKey,
      required int resourceId,
      required String content,
      Value<String?> authorName,
      Value<String?> resourceName,
      required String language,
    });
typedef $$TafsirsTableUpdateCompanionBuilder =
    TafsirsCompanion Function({
      Value<int> id,
      Value<String> verseKey,
      Value<int> resourceId,
      Value<String> content,
      Value<String?> authorName,
      Value<String?> resourceName,
      Value<String> language,
    });

class $$TafsirsTableFilterComposer
    extends Composer<_$QuranDatabase, $TafsirsTable> {
  $$TafsirsTableFilterComposer({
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

  ColumnFilters<String> get verseKey => $composableBuilder(
    column: $table.verseKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resourceId => $composableBuilder(
    column: $table.resourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resourceName => $composableBuilder(
    column: $table.resourceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TafsirsTableOrderingComposer
    extends Composer<_$QuranDatabase, $TafsirsTable> {
  $$TafsirsTableOrderingComposer({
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

  ColumnOrderings<String> get verseKey => $composableBuilder(
    column: $table.verseKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resourceId => $composableBuilder(
    column: $table.resourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resourceName => $composableBuilder(
    column: $table.resourceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TafsirsTableAnnotationComposer
    extends Composer<_$QuranDatabase, $TafsirsTable> {
  $$TafsirsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get verseKey =>
      $composableBuilder(column: $table.verseKey, builder: (column) => column);

  GeneratedColumn<int> get resourceId => $composableBuilder(
    column: $table.resourceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resourceName => $composableBuilder(
    column: $table.resourceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);
}

class $$TafsirsTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $TafsirsTable,
          Tafsir,
          $$TafsirsTableFilterComposer,
          $$TafsirsTableOrderingComposer,
          $$TafsirsTableAnnotationComposer,
          $$TafsirsTableCreateCompanionBuilder,
          $$TafsirsTableUpdateCompanionBuilder,
          (Tafsir, BaseReferences<_$QuranDatabase, $TafsirsTable, Tafsir>),
          Tafsir,
          PrefetchHooks Function()
        > {
  $$TafsirsTableTableManager(_$QuranDatabase db, $TafsirsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TafsirsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TafsirsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TafsirsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> verseKey = const Value.absent(),
                Value<int> resourceId = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> authorName = const Value.absent(),
                Value<String?> resourceName = const Value.absent(),
                Value<String> language = const Value.absent(),
              }) => TafsirsCompanion(
                id: id,
                verseKey: verseKey,
                resourceId: resourceId,
                content: content,
                authorName: authorName,
                resourceName: resourceName,
                language: language,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String verseKey,
                required int resourceId,
                required String content,
                Value<String?> authorName = const Value.absent(),
                Value<String?> resourceName = const Value.absent(),
                required String language,
              }) => TafsirsCompanion.insert(
                id: id,
                verseKey: verseKey,
                resourceId: resourceId,
                content: content,
                authorName: authorName,
                resourceName: resourceName,
                language: language,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TafsirsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $TafsirsTable,
      Tafsir,
      $$TafsirsTableFilterComposer,
      $$TafsirsTableOrderingComposer,
      $$TafsirsTableAnnotationComposer,
      $$TafsirsTableCreateCompanionBuilder,
      $$TafsirsTableUpdateCompanionBuilder,
      (Tafsir, BaseReferences<_$QuranDatabase, $TafsirsTable, Tafsir>),
      Tafsir,
      PrefetchHooks Function()
    >;
typedef $$RecitersTableCreateCompanionBuilder =
    RecitersCompanion Function({
      required int id,
      required String recitationType,
      required String name,
      Value<String?> arabicName,
      Value<String?> style,
      Value<String?> languageName,
      Value<int> rowid,
    });
typedef $$RecitersTableUpdateCompanionBuilder =
    RecitersCompanion Function({
      Value<int> id,
      Value<String> recitationType,
      Value<String> name,
      Value<String?> arabicName,
      Value<String?> style,
      Value<String?> languageName,
      Value<int> rowid,
    });

class $$RecitersTableFilterComposer
    extends Composer<_$QuranDatabase, $RecitersTable> {
  $$RecitersTableFilterComposer({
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

  ColumnFilters<String> get recitationType => $composableBuilder(
    column: $table.recitationType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get arabicName => $composableBuilder(
    column: $table.arabicName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageName => $composableBuilder(
    column: $table.languageName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecitersTableOrderingComposer
    extends Composer<_$QuranDatabase, $RecitersTable> {
  $$RecitersTableOrderingComposer({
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

  ColumnOrderings<String> get recitationType => $composableBuilder(
    column: $table.recitationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get arabicName => $composableBuilder(
    column: $table.arabicName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageName => $composableBuilder(
    column: $table.languageName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecitersTableAnnotationComposer
    extends Composer<_$QuranDatabase, $RecitersTable> {
  $$RecitersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get recitationType => $composableBuilder(
    column: $table.recitationType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get arabicName => $composableBuilder(
    column: $table.arabicName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get style =>
      $composableBuilder(column: $table.style, builder: (column) => column);

  GeneratedColumn<String> get languageName => $composableBuilder(
    column: $table.languageName,
    builder: (column) => column,
  );
}

class $$RecitersTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $RecitersTable,
          Reciter,
          $$RecitersTableFilterComposer,
          $$RecitersTableOrderingComposer,
          $$RecitersTableAnnotationComposer,
          $$RecitersTableCreateCompanionBuilder,
          $$RecitersTableUpdateCompanionBuilder,
          (Reciter, BaseReferences<_$QuranDatabase, $RecitersTable, Reciter>),
          Reciter,
          PrefetchHooks Function()
        > {
  $$RecitersTableTableManager(_$QuranDatabase db, $RecitersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecitersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecitersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecitersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> recitationType = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> arabicName = const Value.absent(),
                Value<String?> style = const Value.absent(),
                Value<String?> languageName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecitersCompanion(
                id: id,
                recitationType: recitationType,
                name: name,
                arabicName: arabicName,
                style: style,
                languageName: languageName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int id,
                required String recitationType,
                required String name,
                Value<String?> arabicName = const Value.absent(),
                Value<String?> style = const Value.absent(),
                Value<String?> languageName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecitersCompanion.insert(
                id: id,
                recitationType: recitationType,
                name: name,
                arabicName: arabicName,
                style: style,
                languageName: languageName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecitersTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $RecitersTable,
      Reciter,
      $$RecitersTableFilterComposer,
      $$RecitersTableOrderingComposer,
      $$RecitersTableAnnotationComposer,
      $$RecitersTableCreateCompanionBuilder,
      $$RecitersTableUpdateCompanionBuilder,
      (Reciter, BaseReferences<_$QuranDatabase, $RecitersTable, Reciter>),
      Reciter,
      PrefetchHooks Function()
    >;
typedef $$RecitationsTableCreateCompanionBuilder =
    RecitationsCompanion Function({
      Value<int> id,
      required int reciterId,
      required int chapterId,
      required String verseKey,
      required String audioUrl,
      Value<int> durationMs,
      Value<bool> isChapterLevel,
      Value<String?> segmentsJson,
    });
typedef $$RecitationsTableUpdateCompanionBuilder =
    RecitationsCompanion Function({
      Value<int> id,
      Value<int> reciterId,
      Value<int> chapterId,
      Value<String> verseKey,
      Value<String> audioUrl,
      Value<int> durationMs,
      Value<bool> isChapterLevel,
      Value<String?> segmentsJson,
    });

class $$RecitationsTableFilterComposer
    extends Composer<_$QuranDatabase, $RecitationsTable> {
  $$RecitationsTableFilterComposer({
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

  ColumnFilters<int> get reciterId => $composableBuilder(
    column: $table.reciterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verseKey => $composableBuilder(
    column: $table.verseKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioUrl => $composableBuilder(
    column: $table.audioUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isChapterLevel => $composableBuilder(
    column: $table.isChapterLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get segmentsJson => $composableBuilder(
    column: $table.segmentsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecitationsTableOrderingComposer
    extends Composer<_$QuranDatabase, $RecitationsTable> {
  $$RecitationsTableOrderingComposer({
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

  ColumnOrderings<int> get reciterId => $composableBuilder(
    column: $table.reciterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verseKey => $composableBuilder(
    column: $table.verseKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioUrl => $composableBuilder(
    column: $table.audioUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isChapterLevel => $composableBuilder(
    column: $table.isChapterLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get segmentsJson => $composableBuilder(
    column: $table.segmentsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecitationsTableAnnotationComposer
    extends Composer<_$QuranDatabase, $RecitationsTable> {
  $$RecitationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get reciterId =>
      $composableBuilder(column: $table.reciterId, builder: (column) => column);

  GeneratedColumn<int> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<String> get verseKey =>
      $composableBuilder(column: $table.verseKey, builder: (column) => column);

  GeneratedColumn<String> get audioUrl =>
      $composableBuilder(column: $table.audioUrl, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isChapterLevel => $composableBuilder(
    column: $table.isChapterLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get segmentsJson => $composableBuilder(
    column: $table.segmentsJson,
    builder: (column) => column,
  );
}

class $$RecitationsTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $RecitationsTable,
          Recitation,
          $$RecitationsTableFilterComposer,
          $$RecitationsTableOrderingComposer,
          $$RecitationsTableAnnotationComposer,
          $$RecitationsTableCreateCompanionBuilder,
          $$RecitationsTableUpdateCompanionBuilder,
          (
            Recitation,
            BaseReferences<_$QuranDatabase, $RecitationsTable, Recitation>,
          ),
          Recitation,
          PrefetchHooks Function()
        > {
  $$RecitationsTableTableManager(_$QuranDatabase db, $RecitationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecitationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecitationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecitationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> reciterId = const Value.absent(),
                Value<int> chapterId = const Value.absent(),
                Value<String> verseKey = const Value.absent(),
                Value<String> audioUrl = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<bool> isChapterLevel = const Value.absent(),
                Value<String?> segmentsJson = const Value.absent(),
              }) => RecitationsCompanion(
                id: id,
                reciterId: reciterId,
                chapterId: chapterId,
                verseKey: verseKey,
                audioUrl: audioUrl,
                durationMs: durationMs,
                isChapterLevel: isChapterLevel,
                segmentsJson: segmentsJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int reciterId,
                required int chapterId,
                required String verseKey,
                required String audioUrl,
                Value<int> durationMs = const Value.absent(),
                Value<bool> isChapterLevel = const Value.absent(),
                Value<String?> segmentsJson = const Value.absent(),
              }) => RecitationsCompanion.insert(
                id: id,
                reciterId: reciterId,
                chapterId: chapterId,
                verseKey: verseKey,
                audioUrl: audioUrl,
                durationMs: durationMs,
                isChapterLevel: isChapterLevel,
                segmentsJson: segmentsJson,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecitationsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $RecitationsTable,
      Recitation,
      $$RecitationsTableFilterComposer,
      $$RecitationsTableOrderingComposer,
      $$RecitationsTableAnnotationComposer,
      $$RecitationsTableCreateCompanionBuilder,
      $$RecitationsTableUpdateCompanionBuilder,
      (
        Recitation,
        BaseReferences<_$QuranDatabase, $RecitationsTable, Recitation>,
      ),
      Recitation,
      PrefetchHooks Function()
    >;
typedef $$BookmarksTableCreateCompanionBuilder =
    BookmarksCompanion Function({
      Value<int> id,
      required String verseKey,
      required DateTime createdAt,
      Value<String?> note,
      Value<int?> highlightColor,
    });
typedef $$BookmarksTableUpdateCompanionBuilder =
    BookmarksCompanion Function({
      Value<int> id,
      Value<String> verseKey,
      Value<DateTime> createdAt,
      Value<String?> note,
      Value<int?> highlightColor,
    });

class $$BookmarksTableFilterComposer
    extends Composer<_$QuranDatabase, $BookmarksTable> {
  $$BookmarksTableFilterComposer({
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

  ColumnFilters<String> get verseKey => $composableBuilder(
    column: $table.verseKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get highlightColor => $composableBuilder(
    column: $table.highlightColor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookmarksTableOrderingComposer
    extends Composer<_$QuranDatabase, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({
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

  ColumnOrderings<String> get verseKey => $composableBuilder(
    column: $table.verseKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get highlightColor => $composableBuilder(
    column: $table.highlightColor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookmarksTableAnnotationComposer
    extends Composer<_$QuranDatabase, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get verseKey =>
      $composableBuilder(column: $table.verseKey, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get highlightColor => $composableBuilder(
    column: $table.highlightColor,
    builder: (column) => column,
  );
}

class $$BookmarksTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $BookmarksTable,
          Bookmark,
          $$BookmarksTableFilterComposer,
          $$BookmarksTableOrderingComposer,
          $$BookmarksTableAnnotationComposer,
          $$BookmarksTableCreateCompanionBuilder,
          $$BookmarksTableUpdateCompanionBuilder,
          (
            Bookmark,
            BaseReferences<_$QuranDatabase, $BookmarksTable, Bookmark>,
          ),
          Bookmark,
          PrefetchHooks Function()
        > {
  $$BookmarksTableTableManager(_$QuranDatabase db, $BookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> verseKey = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> highlightColor = const Value.absent(),
              }) => BookmarksCompanion(
                id: id,
                verseKey: verseKey,
                createdAt: createdAt,
                note: note,
                highlightColor: highlightColor,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String verseKey,
                required DateTime createdAt,
                Value<String?> note = const Value.absent(),
                Value<int?> highlightColor = const Value.absent(),
              }) => BookmarksCompanion.insert(
                id: id,
                verseKey: verseKey,
                createdAt: createdAt,
                note: note,
                highlightColor: highlightColor,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $BookmarksTable,
      Bookmark,
      $$BookmarksTableFilterComposer,
      $$BookmarksTableOrderingComposer,
      $$BookmarksTableAnnotationComposer,
      $$BookmarksTableCreateCompanionBuilder,
      $$BookmarksTableUpdateCompanionBuilder,
      (Bookmark, BaseReferences<_$QuranDatabase, $BookmarksTable, Bookmark>),
      Bookmark,
      PrefetchHooks Function()
    >;
typedef $$WirdLogsTableCreateCompanionBuilder =
    WirdLogsCompanion Function({
      required String dateKey,
      Value<int> pagesRead,
      Value<int> goalPages,
      Value<int> lastPageNumber,
      Value<String?> lastVerseKey,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$WirdLogsTableUpdateCompanionBuilder =
    WirdLogsCompanion Function({
      Value<String> dateKey,
      Value<int> pagesRead,
      Value<int> goalPages,
      Value<int> lastPageNumber,
      Value<String?> lastVerseKey,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$WirdLogsTableFilterComposer
    extends Composer<_$QuranDatabase, $WirdLogsTable> {
  $$WirdLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pagesRead => $composableBuilder(
    column: $table.pagesRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get goalPages => $composableBuilder(
    column: $table.goalPages,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPageNumber => $composableBuilder(
    column: $table.lastPageNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastVerseKey => $composableBuilder(
    column: $table.lastVerseKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WirdLogsTableOrderingComposer
    extends Composer<_$QuranDatabase, $WirdLogsTable> {
  $$WirdLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pagesRead => $composableBuilder(
    column: $table.pagesRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get goalPages => $composableBuilder(
    column: $table.goalPages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPageNumber => $composableBuilder(
    column: $table.lastPageNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastVerseKey => $composableBuilder(
    column: $table.lastVerseKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WirdLogsTableAnnotationComposer
    extends Composer<_$QuranDatabase, $WirdLogsTable> {
  $$WirdLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<int> get pagesRead =>
      $composableBuilder(column: $table.pagesRead, builder: (column) => column);

  GeneratedColumn<int> get goalPages =>
      $composableBuilder(column: $table.goalPages, builder: (column) => column);

  GeneratedColumn<int> get lastPageNumber => $composableBuilder(
    column: $table.lastPageNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastVerseKey => $composableBuilder(
    column: $table.lastVerseKey,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WirdLogsTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $WirdLogsTable,
          WirdLog,
          $$WirdLogsTableFilterComposer,
          $$WirdLogsTableOrderingComposer,
          $$WirdLogsTableAnnotationComposer,
          $$WirdLogsTableCreateCompanionBuilder,
          $$WirdLogsTableUpdateCompanionBuilder,
          (WirdLog, BaseReferences<_$QuranDatabase, $WirdLogsTable, WirdLog>),
          WirdLog,
          PrefetchHooks Function()
        > {
  $$WirdLogsTableTableManager(_$QuranDatabase db, $WirdLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WirdLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WirdLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WirdLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> dateKey = const Value.absent(),
                Value<int> pagesRead = const Value.absent(),
                Value<int> goalPages = const Value.absent(),
                Value<int> lastPageNumber = const Value.absent(),
                Value<String?> lastVerseKey = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WirdLogsCompanion(
                dateKey: dateKey,
                pagesRead: pagesRead,
                goalPages: goalPages,
                lastPageNumber: lastPageNumber,
                lastVerseKey: lastVerseKey,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dateKey,
                Value<int> pagesRead = const Value.absent(),
                Value<int> goalPages = const Value.absent(),
                Value<int> lastPageNumber = const Value.absent(),
                Value<String?> lastVerseKey = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WirdLogsCompanion.insert(
                dateKey: dateKey,
                pagesRead: pagesRead,
                goalPages: goalPages,
                lastPageNumber: lastPageNumber,
                lastVerseKey: lastVerseKey,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WirdLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $WirdLogsTable,
      WirdLog,
      $$WirdLogsTableFilterComposer,
      $$WirdLogsTableOrderingComposer,
      $$WirdLogsTableAnnotationComposer,
      $$WirdLogsTableCreateCompanionBuilder,
      $$WirdLogsTableUpdateCompanionBuilder,
      (WirdLog, BaseReferences<_$QuranDatabase, $WirdLogsTable, WirdLog>),
      WirdLog,
      PrefetchHooks Function()
    >;
typedef $$ReadingProgressTableCreateCompanionBuilder =
    ReadingProgressCompanion Function({
      Value<int> id,
      required String lastVerseKey,
      required int lastChapterId,
      Value<double> scrollPosition,
      required DateTime updatedAt,
    });
typedef $$ReadingProgressTableUpdateCompanionBuilder =
    ReadingProgressCompanion Function({
      Value<int> id,
      Value<String> lastVerseKey,
      Value<int> lastChapterId,
      Value<double> scrollPosition,
      Value<DateTime> updatedAt,
    });

class $$ReadingProgressTableFilterComposer
    extends Composer<_$QuranDatabase, $ReadingProgressTable> {
  $$ReadingProgressTableFilterComposer({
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

  ColumnFilters<String> get lastVerseKey => $composableBuilder(
    column: $table.lastVerseKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastChapterId => $composableBuilder(
    column: $table.lastChapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get scrollPosition => $composableBuilder(
    column: $table.scrollPosition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingProgressTableOrderingComposer
    extends Composer<_$QuranDatabase, $ReadingProgressTable> {
  $$ReadingProgressTableOrderingComposer({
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

  ColumnOrderings<String> get lastVerseKey => $composableBuilder(
    column: $table.lastVerseKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastChapterId => $composableBuilder(
    column: $table.lastChapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get scrollPosition => $composableBuilder(
    column: $table.scrollPosition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingProgressTableAnnotationComposer
    extends Composer<_$QuranDatabase, $ReadingProgressTable> {
  $$ReadingProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get lastVerseKey => $composableBuilder(
    column: $table.lastVerseKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastChapterId => $composableBuilder(
    column: $table.lastChapterId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get scrollPosition => $composableBuilder(
    column: $table.scrollPosition,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ReadingProgressTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $ReadingProgressTable,
          ReadingProgressData,
          $$ReadingProgressTableFilterComposer,
          $$ReadingProgressTableOrderingComposer,
          $$ReadingProgressTableAnnotationComposer,
          $$ReadingProgressTableCreateCompanionBuilder,
          $$ReadingProgressTableUpdateCompanionBuilder,
          (
            ReadingProgressData,
            BaseReferences<
              _$QuranDatabase,
              $ReadingProgressTable,
              ReadingProgressData
            >,
          ),
          ReadingProgressData,
          PrefetchHooks Function()
        > {
  $$ReadingProgressTableTableManager(
    _$QuranDatabase db,
    $ReadingProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> lastVerseKey = const Value.absent(),
                Value<int> lastChapterId = const Value.absent(),
                Value<double> scrollPosition = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ReadingProgressCompanion(
                id: id,
                lastVerseKey: lastVerseKey,
                lastChapterId: lastChapterId,
                scrollPosition: scrollPosition,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String lastVerseKey,
                required int lastChapterId,
                Value<double> scrollPosition = const Value.absent(),
                required DateTime updatedAt,
              }) => ReadingProgressCompanion.insert(
                id: id,
                lastVerseKey: lastVerseKey,
                lastChapterId: lastChapterId,
                scrollPosition: scrollPosition,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadingProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $ReadingProgressTable,
      ReadingProgressData,
      $$ReadingProgressTableFilterComposer,
      $$ReadingProgressTableOrderingComposer,
      $$ReadingProgressTableAnnotationComposer,
      $$ReadingProgressTableCreateCompanionBuilder,
      $$ReadingProgressTableUpdateCompanionBuilder,
      (
        ReadingProgressData,
        BaseReferences<
          _$QuranDatabase,
          $ReadingProgressTable,
          ReadingProgressData
        >,
      ),
      ReadingProgressData,
      PrefetchHooks Function()
    >;
typedef $$DownloadsTableCreateCompanionBuilder =
    DownloadsCompanion Function({
      Value<int> id,
      required int reciterId,
      required int chapterId,
      required String recitationType,
      required String filePath,
      Value<int> fileSize,
      Value<int> bytesDownloaded,
      required String downloadStatus,
      required DateTime updatedAt,
    });
typedef $$DownloadsTableUpdateCompanionBuilder =
    DownloadsCompanion Function({
      Value<int> id,
      Value<int> reciterId,
      Value<int> chapterId,
      Value<String> recitationType,
      Value<String> filePath,
      Value<int> fileSize,
      Value<int> bytesDownloaded,
      Value<String> downloadStatus,
      Value<DateTime> updatedAt,
    });

class $$DownloadsTableFilterComposer
    extends Composer<_$QuranDatabase, $DownloadsTable> {
  $$DownloadsTableFilterComposer({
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

  ColumnFilters<int> get reciterId => $composableBuilder(
    column: $table.reciterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recitationType => $composableBuilder(
    column: $table.recitationType,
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

  ColumnFilters<int> get bytesDownloaded => $composableBuilder(
    column: $table.bytesDownloaded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get downloadStatus => $composableBuilder(
    column: $table.downloadStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DownloadsTableOrderingComposer
    extends Composer<_$QuranDatabase, $DownloadsTable> {
  $$DownloadsTableOrderingComposer({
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

  ColumnOrderings<int> get reciterId => $composableBuilder(
    column: $table.reciterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recitationType => $composableBuilder(
    column: $table.recitationType,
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

  ColumnOrderings<int> get bytesDownloaded => $composableBuilder(
    column: $table.bytesDownloaded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get downloadStatus => $composableBuilder(
    column: $table.downloadStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DownloadsTableAnnotationComposer
    extends Composer<_$QuranDatabase, $DownloadsTable> {
  $$DownloadsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get reciterId =>
      $composableBuilder(column: $table.reciterId, builder: (column) => column);

  GeneratedColumn<int> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<String> get recitationType => $composableBuilder(
    column: $table.recitationType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<int> get bytesDownloaded => $composableBuilder(
    column: $table.bytesDownloaded,
    builder: (column) => column,
  );

  GeneratedColumn<String> get downloadStatus => $composableBuilder(
    column: $table.downloadStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DownloadsTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $DownloadsTable,
          Download,
          $$DownloadsTableFilterComposer,
          $$DownloadsTableOrderingComposer,
          $$DownloadsTableAnnotationComposer,
          $$DownloadsTableCreateCompanionBuilder,
          $$DownloadsTableUpdateCompanionBuilder,
          (
            Download,
            BaseReferences<_$QuranDatabase, $DownloadsTable, Download>,
          ),
          Download,
          PrefetchHooks Function()
        > {
  $$DownloadsTableTableManager(_$QuranDatabase db, $DownloadsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DownloadsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> reciterId = const Value.absent(),
                Value<int> chapterId = const Value.absent(),
                Value<String> recitationType = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<int> fileSize = const Value.absent(),
                Value<int> bytesDownloaded = const Value.absent(),
                Value<String> downloadStatus = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => DownloadsCompanion(
                id: id,
                reciterId: reciterId,
                chapterId: chapterId,
                recitationType: recitationType,
                filePath: filePath,
                fileSize: fileSize,
                bytesDownloaded: bytesDownloaded,
                downloadStatus: downloadStatus,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int reciterId,
                required int chapterId,
                required String recitationType,
                required String filePath,
                Value<int> fileSize = const Value.absent(),
                Value<int> bytesDownloaded = const Value.absent(),
                required String downloadStatus,
                required DateTime updatedAt,
              }) => DownloadsCompanion.insert(
                id: id,
                reciterId: reciterId,
                chapterId: chapterId,
                recitationType: recitationType,
                filePath: filePath,
                fileSize: fileSize,
                bytesDownloaded: bytesDownloaded,
                downloadStatus: downloadStatus,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DownloadsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $DownloadsTable,
      Download,
      $$DownloadsTableFilterComposer,
      $$DownloadsTableOrderingComposer,
      $$DownloadsTableAnnotationComposer,
      $$DownloadsTableCreateCompanionBuilder,
      $$DownloadsTableUpdateCompanionBuilder,
      (Download, BaseReferences<_$QuranDatabase, $DownloadsTable, Download>),
      Download,
      PrefetchHooks Function()
    >;
typedef $$SyncStateTableCreateCompanionBuilder =
    SyncStateCompanion Function({
      Value<int> id,
      required String resourceFilter,
      Value<String?> syncToken,
      Value<DateTime?> lastSuccessfulSync,
      Value<String> status,
      Value<String?> lastError,
    });
typedef $$SyncStateTableUpdateCompanionBuilder =
    SyncStateCompanion Function({
      Value<int> id,
      Value<String> resourceFilter,
      Value<String?> syncToken,
      Value<DateTime?> lastSuccessfulSync,
      Value<String> status,
      Value<String?> lastError,
    });

class $$SyncStateTableFilterComposer
    extends Composer<_$QuranDatabase, $SyncStateTable> {
  $$SyncStateTableFilterComposer({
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

  ColumnFilters<String> get resourceFilter => $composableBuilder(
    column: $table.resourceFilter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncToken => $composableBuilder(
    column: $table.syncToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSuccessfulSync => $composableBuilder(
    column: $table.lastSuccessfulSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncStateTableOrderingComposer
    extends Composer<_$QuranDatabase, $SyncStateTable> {
  $$SyncStateTableOrderingComposer({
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

  ColumnOrderings<String> get resourceFilter => $composableBuilder(
    column: $table.resourceFilter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncToken => $composableBuilder(
    column: $table.syncToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSuccessfulSync => $composableBuilder(
    column: $table.lastSuccessfulSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStateTableAnnotationComposer
    extends Composer<_$QuranDatabase, $SyncStateTable> {
  $$SyncStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get resourceFilter => $composableBuilder(
    column: $table.resourceFilter,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncToken =>
      $composableBuilder(column: $table.syncToken, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSuccessfulSync => $composableBuilder(
    column: $table.lastSuccessfulSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$SyncStateTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $SyncStateTable,
          SyncStateData,
          $$SyncStateTableFilterComposer,
          $$SyncStateTableOrderingComposer,
          $$SyncStateTableAnnotationComposer,
          $$SyncStateTableCreateCompanionBuilder,
          $$SyncStateTableUpdateCompanionBuilder,
          (
            SyncStateData,
            BaseReferences<_$QuranDatabase, $SyncStateTable, SyncStateData>,
          ),
          SyncStateData,
          PrefetchHooks Function()
        > {
  $$SyncStateTableTableManager(_$QuranDatabase db, $SyncStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> resourceFilter = const Value.absent(),
                Value<String?> syncToken = const Value.absent(),
                Value<DateTime?> lastSuccessfulSync = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => SyncStateCompanion(
                id: id,
                resourceFilter: resourceFilter,
                syncToken: syncToken,
                lastSuccessfulSync: lastSuccessfulSync,
                status: status,
                lastError: lastError,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String resourceFilter,
                Value<String?> syncToken = const Value.absent(),
                Value<DateTime?> lastSuccessfulSync = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => SyncStateCompanion.insert(
                id: id,
                resourceFilter: resourceFilter,
                syncToken: syncToken,
                lastSuccessfulSync: lastSuccessfulSync,
                status: status,
                lastError: lastError,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncStateTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $SyncStateTable,
      SyncStateData,
      $$SyncStateTableFilterComposer,
      $$SyncStateTableOrderingComposer,
      $$SyncStateTableAnnotationComposer,
      $$SyncStateTableCreateCompanionBuilder,
      $$SyncStateTableUpdateCompanionBuilder,
      (
        SyncStateData,
        BaseReferences<_$QuranDatabase, $SyncStateTable, SyncStateData>,
      ),
      SyncStateData,
      PrefetchHooks Function()
    >;
typedef $$QuranResourcesCatalogTableCreateCompanionBuilder =
    QuranResourcesCatalogCompanion Function({
      required String resourceType,
      required int resourceId,
      required String name,
      Value<String?> authorName,
      Value<String?> languageName,
      Value<String?> slug,
      Value<int> rowid,
    });
typedef $$QuranResourcesCatalogTableUpdateCompanionBuilder =
    QuranResourcesCatalogCompanion Function({
      Value<String> resourceType,
      Value<int> resourceId,
      Value<String> name,
      Value<String?> authorName,
      Value<String?> languageName,
      Value<String?> slug,
      Value<int> rowid,
    });

class $$QuranResourcesCatalogTableFilterComposer
    extends Composer<_$QuranDatabase, $QuranResourcesCatalogTable> {
  $$QuranResourcesCatalogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get resourceType => $composableBuilder(
    column: $table.resourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resourceId => $composableBuilder(
    column: $table.resourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageName => $composableBuilder(
    column: $table.languageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuranResourcesCatalogTableOrderingComposer
    extends Composer<_$QuranDatabase, $QuranResourcesCatalogTable> {
  $$QuranResourcesCatalogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get resourceType => $composableBuilder(
    column: $table.resourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resourceId => $composableBuilder(
    column: $table.resourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageName => $composableBuilder(
    column: $table.languageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuranResourcesCatalogTableAnnotationComposer
    extends Composer<_$QuranDatabase, $QuranResourcesCatalogTable> {
  $$QuranResourcesCatalogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get resourceType => $composableBuilder(
    column: $table.resourceType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get resourceId => $composableBuilder(
    column: $table.resourceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get languageName => $composableBuilder(
    column: $table.languageName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);
}

class $$QuranResourcesCatalogTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $QuranResourcesCatalogTable,
          QuranResourcesCatalogData,
          $$QuranResourcesCatalogTableFilterComposer,
          $$QuranResourcesCatalogTableOrderingComposer,
          $$QuranResourcesCatalogTableAnnotationComposer,
          $$QuranResourcesCatalogTableCreateCompanionBuilder,
          $$QuranResourcesCatalogTableUpdateCompanionBuilder,
          (
            QuranResourcesCatalogData,
            BaseReferences<
              _$QuranDatabase,
              $QuranResourcesCatalogTable,
              QuranResourcesCatalogData
            >,
          ),
          QuranResourcesCatalogData,
          PrefetchHooks Function()
        > {
  $$QuranResourcesCatalogTableTableManager(
    _$QuranDatabase db,
    $QuranResourcesCatalogTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuranResourcesCatalogTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$QuranResourcesCatalogTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$QuranResourcesCatalogTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> resourceType = const Value.absent(),
                Value<int> resourceId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> authorName = const Value.absent(),
                Value<String?> languageName = const Value.absent(),
                Value<String?> slug = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuranResourcesCatalogCompanion(
                resourceType: resourceType,
                resourceId: resourceId,
                name: name,
                authorName: authorName,
                languageName: languageName,
                slug: slug,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String resourceType,
                required int resourceId,
                required String name,
                Value<String?> authorName = const Value.absent(),
                Value<String?> languageName = const Value.absent(),
                Value<String?> slug = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuranResourcesCatalogCompanion.insert(
                resourceType: resourceType,
                resourceId: resourceId,
                name: name,
                authorName: authorName,
                languageName: languageName,
                slug: slug,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuranResourcesCatalogTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $QuranResourcesCatalogTable,
      QuranResourcesCatalogData,
      $$QuranResourcesCatalogTableFilterComposer,
      $$QuranResourcesCatalogTableOrderingComposer,
      $$QuranResourcesCatalogTableAnnotationComposer,
      $$QuranResourcesCatalogTableCreateCompanionBuilder,
      $$QuranResourcesCatalogTableUpdateCompanionBuilder,
      (
        QuranResourcesCatalogData,
        BaseReferences<
          _$QuranDatabase,
          $QuranResourcesCatalogTable,
          QuranResourcesCatalogData
        >,
      ),
      QuranResourcesCatalogData,
      PrefetchHooks Function()
    >;
typedef $$AyahReflectionsTableCreateCompanionBuilder =
    AyahReflectionsCompanion Function({
      Value<int> id,
      required String messageId,
      required int surahNumber,
      required int ayahNumber,
      required String content,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$AyahReflectionsTableUpdateCompanionBuilder =
    AyahReflectionsCompanion Function({
      Value<int> id,
      Value<String> messageId,
      Value<int> surahNumber,
      Value<int> ayahNumber,
      Value<String> content,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$AyahReflectionsTableFilterComposer
    extends Composer<_$QuranDatabase, $AyahReflectionsTable> {
  $$AyahReflectionsTableFilterComposer({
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

  ColumnFilters<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get surahNumber => $composableBuilder(
    column: $table.surahNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AyahReflectionsTableOrderingComposer
    extends Composer<_$QuranDatabase, $AyahReflectionsTable> {
  $$AyahReflectionsTableOrderingComposer({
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

  ColumnOrderings<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get surahNumber => $composableBuilder(
    column: $table.surahNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AyahReflectionsTableAnnotationComposer
    extends Composer<_$QuranDatabase, $AyahReflectionsTable> {
  $$AyahReflectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<int> get surahNumber => $composableBuilder(
    column: $table.surahNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AyahReflectionsTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $AyahReflectionsTable,
          AyahReflection,
          $$AyahReflectionsTableFilterComposer,
          $$AyahReflectionsTableOrderingComposer,
          $$AyahReflectionsTableAnnotationComposer,
          $$AyahReflectionsTableCreateCompanionBuilder,
          $$AyahReflectionsTableUpdateCompanionBuilder,
          (
            AyahReflection,
            BaseReferences<
              _$QuranDatabase,
              $AyahReflectionsTable,
              AyahReflection
            >,
          ),
          AyahReflection,
          PrefetchHooks Function()
        > {
  $$AyahReflectionsTableTableManager(
    _$QuranDatabase db,
    $AyahReflectionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AyahReflectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AyahReflectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AyahReflectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> messageId = const Value.absent(),
                Value<int> surahNumber = const Value.absent(),
                Value<int> ayahNumber = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => AyahReflectionsCompanion(
                id: id,
                messageId: messageId,
                surahNumber: surahNumber,
                ayahNumber: ayahNumber,
                content: content,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String messageId,
                required int surahNumber,
                required int ayahNumber,
                required String content,
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => AyahReflectionsCompanion.insert(
                id: id,
                messageId: messageId,
                surahNumber: surahNumber,
                ayahNumber: ayahNumber,
                content: content,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AyahReflectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $AyahReflectionsTable,
      AyahReflection,
      $$AyahReflectionsTableFilterComposer,
      $$AyahReflectionsTableOrderingComposer,
      $$AyahReflectionsTableAnnotationComposer,
      $$AyahReflectionsTableCreateCompanionBuilder,
      $$AyahReflectionsTableUpdateCompanionBuilder,
      (
        AyahReflection,
        BaseReferences<_$QuranDatabase, $AyahReflectionsTable, AyahReflection>,
      ),
      AyahReflection,
      PrefetchHooks Function()
    >;
typedef $$AyahDailyActionsTableCreateCompanionBuilder =
    AyahDailyActionsCompanion Function({
      required String messageId,
      required String dateKey,
      required String status,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$AyahDailyActionsTableUpdateCompanionBuilder =
    AyahDailyActionsCompanion Function({
      Value<String> messageId,
      Value<String> dateKey,
      Value<String> status,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AyahDailyActionsTableFilterComposer
    extends Composer<_$QuranDatabase, $AyahDailyActionsTable> {
  $$AyahDailyActionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AyahDailyActionsTableOrderingComposer
    extends Composer<_$QuranDatabase, $AyahDailyActionsTable> {
  $$AyahDailyActionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AyahDailyActionsTableAnnotationComposer
    extends Composer<_$QuranDatabase, $AyahDailyActionsTable> {
  $$AyahDailyActionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AyahDailyActionsTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $AyahDailyActionsTable,
          AyahDailyAction,
          $$AyahDailyActionsTableFilterComposer,
          $$AyahDailyActionsTableOrderingComposer,
          $$AyahDailyActionsTableAnnotationComposer,
          $$AyahDailyActionsTableCreateCompanionBuilder,
          $$AyahDailyActionsTableUpdateCompanionBuilder,
          (
            AyahDailyAction,
            BaseReferences<
              _$QuranDatabase,
              $AyahDailyActionsTable,
              AyahDailyAction
            >,
          ),
          AyahDailyAction,
          PrefetchHooks Function()
        > {
  $$AyahDailyActionsTableTableManager(
    _$QuranDatabase db,
    $AyahDailyActionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AyahDailyActionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AyahDailyActionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AyahDailyActionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> messageId = const Value.absent(),
                Value<String> dateKey = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AyahDailyActionsCompanion(
                messageId: messageId,
                dateKey: dateKey,
                status: status,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String messageId,
                required String dateKey,
                required String status,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AyahDailyActionsCompanion.insert(
                messageId: messageId,
                dateKey: dateKey,
                status: status,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AyahDailyActionsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $AyahDailyActionsTable,
      AyahDailyAction,
      $$AyahDailyActionsTableFilterComposer,
      $$AyahDailyActionsTableOrderingComposer,
      $$AyahDailyActionsTableAnnotationComposer,
      $$AyahDailyActionsTableCreateCompanionBuilder,
      $$AyahDailyActionsTableUpdateCompanionBuilder,
      (
        AyahDailyAction,
        BaseReferences<
          _$QuranDatabase,
          $AyahDailyActionsTable,
          AyahDailyAction
        >,
      ),
      AyahDailyAction,
      PrefetchHooks Function()
    >;
typedef $$AyahViewHistoryTableCreateCompanionBuilder =
    AyahViewHistoryCompanion Function({
      Value<int> id,
      required String messageId,
      required int surahNumber,
      required int ayahNumber,
      required DateTime viewedAt,
      Value<String> source,
    });
typedef $$AyahViewHistoryTableUpdateCompanionBuilder =
    AyahViewHistoryCompanion Function({
      Value<int> id,
      Value<String> messageId,
      Value<int> surahNumber,
      Value<int> ayahNumber,
      Value<DateTime> viewedAt,
      Value<String> source,
    });

class $$AyahViewHistoryTableFilterComposer
    extends Composer<_$QuranDatabase, $AyahViewHistoryTable> {
  $$AyahViewHistoryTableFilterComposer({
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

  ColumnFilters<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get surahNumber => $composableBuilder(
    column: $table.surahNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get viewedAt => $composableBuilder(
    column: $table.viewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AyahViewHistoryTableOrderingComposer
    extends Composer<_$QuranDatabase, $AyahViewHistoryTable> {
  $$AyahViewHistoryTableOrderingComposer({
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

  ColumnOrderings<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get surahNumber => $composableBuilder(
    column: $table.surahNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get viewedAt => $composableBuilder(
    column: $table.viewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AyahViewHistoryTableAnnotationComposer
    extends Composer<_$QuranDatabase, $AyahViewHistoryTable> {
  $$AyahViewHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<int> get surahNumber => $composableBuilder(
    column: $table.surahNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ayahNumber => $composableBuilder(
    column: $table.ayahNumber,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get viewedAt =>
      $composableBuilder(column: $table.viewedAt, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$AyahViewHistoryTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $AyahViewHistoryTable,
          AyahViewHistoryData,
          $$AyahViewHistoryTableFilterComposer,
          $$AyahViewHistoryTableOrderingComposer,
          $$AyahViewHistoryTableAnnotationComposer,
          $$AyahViewHistoryTableCreateCompanionBuilder,
          $$AyahViewHistoryTableUpdateCompanionBuilder,
          (
            AyahViewHistoryData,
            BaseReferences<
              _$QuranDatabase,
              $AyahViewHistoryTable,
              AyahViewHistoryData
            >,
          ),
          AyahViewHistoryData,
          PrefetchHooks Function()
        > {
  $$AyahViewHistoryTableTableManager(
    _$QuranDatabase db,
    $AyahViewHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AyahViewHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AyahViewHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AyahViewHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> messageId = const Value.absent(),
                Value<int> surahNumber = const Value.absent(),
                Value<int> ayahNumber = const Value.absent(),
                Value<DateTime> viewedAt = const Value.absent(),
                Value<String> source = const Value.absent(),
              }) => AyahViewHistoryCompanion(
                id: id,
                messageId: messageId,
                surahNumber: surahNumber,
                ayahNumber: ayahNumber,
                viewedAt: viewedAt,
                source: source,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String messageId,
                required int surahNumber,
                required int ayahNumber,
                required DateTime viewedAt,
                Value<String> source = const Value.absent(),
              }) => AyahViewHistoryCompanion.insert(
                id: id,
                messageId: messageId,
                surahNumber: surahNumber,
                ayahNumber: ayahNumber,
                viewedAt: viewedAt,
                source: source,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AyahViewHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $AyahViewHistoryTable,
      AyahViewHistoryData,
      $$AyahViewHistoryTableFilterComposer,
      $$AyahViewHistoryTableOrderingComposer,
      $$AyahViewHistoryTableAnnotationComposer,
      $$AyahViewHistoryTableCreateCompanionBuilder,
      $$AyahViewHistoryTableUpdateCompanionBuilder,
      (
        AyahViewHistoryData,
        BaseReferences<
          _$QuranDatabase,
          $AyahViewHistoryTable,
          AyahViewHistoryData
        >,
      ),
      AyahViewHistoryData,
      PrefetchHooks Function()
    >;
typedef $$HifzHeartSurahsTableCreateCompanionBuilder =
    HifzHeartSurahsCompanion Function({
      Value<int> surahNumber,
      Value<bool> isMemorized,
      Value<String> colorHex,
      Value<DateTime?> memorizedAt,
      required DateTime updatedAt,
    });
typedef $$HifzHeartSurahsTableUpdateCompanionBuilder =
    HifzHeartSurahsCompanion Function({
      Value<int> surahNumber,
      Value<bool> isMemorized,
      Value<String> colorHex,
      Value<DateTime?> memorizedAt,
      Value<DateTime> updatedAt,
    });

class $$HifzHeartSurahsTableFilterComposer
    extends Composer<_$QuranDatabase, $HifzHeartSurahsTable> {
  $$HifzHeartSurahsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get surahNumber => $composableBuilder(
    column: $table.surahNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMemorized => $composableBuilder(
    column: $table.isMemorized,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get memorizedAt => $composableBuilder(
    column: $table.memorizedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HifzHeartSurahsTableOrderingComposer
    extends Composer<_$QuranDatabase, $HifzHeartSurahsTable> {
  $$HifzHeartSurahsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get surahNumber => $composableBuilder(
    column: $table.surahNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMemorized => $composableBuilder(
    column: $table.isMemorized,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get memorizedAt => $composableBuilder(
    column: $table.memorizedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HifzHeartSurahsTableAnnotationComposer
    extends Composer<_$QuranDatabase, $HifzHeartSurahsTable> {
  $$HifzHeartSurahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get surahNumber => $composableBuilder(
    column: $table.surahNumber,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isMemorized => $composableBuilder(
    column: $table.isMemorized,
    builder: (column) => column,
  );

  GeneratedColumn<String> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<DateTime> get memorizedAt => $composableBuilder(
    column: $table.memorizedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$HifzHeartSurahsTableTableManager
    extends
        RootTableManager<
          _$QuranDatabase,
          $HifzHeartSurahsTable,
          HifzHeartSurah,
          $$HifzHeartSurahsTableFilterComposer,
          $$HifzHeartSurahsTableOrderingComposer,
          $$HifzHeartSurahsTableAnnotationComposer,
          $$HifzHeartSurahsTableCreateCompanionBuilder,
          $$HifzHeartSurahsTableUpdateCompanionBuilder,
          (
            HifzHeartSurah,
            BaseReferences<
              _$QuranDatabase,
              $HifzHeartSurahsTable,
              HifzHeartSurah
            >,
          ),
          HifzHeartSurah,
          PrefetchHooks Function()
        > {
  $$HifzHeartSurahsTableTableManager(
    _$QuranDatabase db,
    $HifzHeartSurahsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HifzHeartSurahsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HifzHeartSurahsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HifzHeartSurahsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> surahNumber = const Value.absent(),
                Value<bool> isMemorized = const Value.absent(),
                Value<String> colorHex = const Value.absent(),
                Value<DateTime?> memorizedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => HifzHeartSurahsCompanion(
                surahNumber: surahNumber,
                isMemorized: isMemorized,
                colorHex: colorHex,
                memorizedAt: memorizedAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> surahNumber = const Value.absent(),
                Value<bool> isMemorized = const Value.absent(),
                Value<String> colorHex = const Value.absent(),
                Value<DateTime?> memorizedAt = const Value.absent(),
                required DateTime updatedAt,
              }) => HifzHeartSurahsCompanion.insert(
                surahNumber: surahNumber,
                isMemorized: isMemorized,
                colorHex: colorHex,
                memorizedAt: memorizedAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HifzHeartSurahsTableProcessedTableManager =
    ProcessedTableManager<
      _$QuranDatabase,
      $HifzHeartSurahsTable,
      HifzHeartSurah,
      $$HifzHeartSurahsTableFilterComposer,
      $$HifzHeartSurahsTableOrderingComposer,
      $$HifzHeartSurahsTableAnnotationComposer,
      $$HifzHeartSurahsTableCreateCompanionBuilder,
      $$HifzHeartSurahsTableUpdateCompanionBuilder,
      (
        HifzHeartSurah,
        BaseReferences<_$QuranDatabase, $HifzHeartSurahsTable, HifzHeartSurah>,
      ),
      HifzHeartSurah,
      PrefetchHooks Function()
    >;

class $QuranDatabaseManager {
  final _$QuranDatabase _db;
  $QuranDatabaseManager(this._db);
  $$ChaptersTableTableManager get chapters =>
      $$ChaptersTableTableManager(_db, _db.chapters);
  $$VersesTableTableManager get verses =>
      $$VersesTableTableManager(_db, _db.verses);
  $$TranslationsTableTableManager get translations =>
      $$TranslationsTableTableManager(_db, _db.translations);
  $$WordTranslationsTableTableManager get wordTranslations =>
      $$WordTranslationsTableTableManager(_db, _db.wordTranslations);
  $$TafsirsTableTableManager get tafsirs =>
      $$TafsirsTableTableManager(_db, _db.tafsirs);
  $$RecitersTableTableManager get reciters =>
      $$RecitersTableTableManager(_db, _db.reciters);
  $$RecitationsTableTableManager get recitations =>
      $$RecitationsTableTableManager(_db, _db.recitations);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$WirdLogsTableTableManager get wirdLogs =>
      $$WirdLogsTableTableManager(_db, _db.wirdLogs);
  $$ReadingProgressTableTableManager get readingProgress =>
      $$ReadingProgressTableTableManager(_db, _db.readingProgress);
  $$DownloadsTableTableManager get downloads =>
      $$DownloadsTableTableManager(_db, _db.downloads);
  $$SyncStateTableTableManager get syncState =>
      $$SyncStateTableTableManager(_db, _db.syncState);
  $$QuranResourcesCatalogTableTableManager get quranResourcesCatalog =>
      $$QuranResourcesCatalogTableTableManager(_db, _db.quranResourcesCatalog);
  $$AyahReflectionsTableTableManager get ayahReflections =>
      $$AyahReflectionsTableTableManager(_db, _db.ayahReflections);
  $$AyahDailyActionsTableTableManager get ayahDailyActions =>
      $$AyahDailyActionsTableTableManager(_db, _db.ayahDailyActions);
  $$AyahViewHistoryTableTableManager get ayahViewHistory =>
      $$AyahViewHistoryTableTableManager(_db, _db.ayahViewHistory);
  $$HifzHeartSurahsTableTableManager get hifzHeartSurahs =>
      $$HifzHeartSurahsTableTableManager(_db, _db.hifzHeartSurahs);
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wellbeing_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetWellbeingLogModelCollection on Isar {
  IsarCollection<WellbeingLogModel> get wellbeingLogModels => this.collection();
}

const WellbeingLogModelSchema = CollectionSchema(
  name: r'WellbeingLogModel',
  id: 7676402548984013767,
  properties: {
    r'date': PropertySchema(
      id: 0,
      name: r'date',
      type: IsarType.dateTime,
    ),
    r'isDeleted': PropertySchema(
      id: 1,
      name: r'isDeleted',
      type: IsarType.bool,
    ),
    r'mindfulMinutes': PropertySchema(
      id: 2,
      name: r'mindfulMinutes',
      type: IsarType.long,
    ),
    r'moodLogged': PropertySchema(
      id: 3,
      name: r'moodLogged',
      type: IsarType.bool,
    ),
    r'moodRating': PropertySchema(
      id: 4,
      name: r'moodRating',
      type: IsarType.long,
    ),
    r'needsSync': PropertySchema(
      id: 5,
      name: r'needsSync',
      type: IsarType.bool,
    ),
    r'note': PropertySchema(
      id: 6,
      name: r'note',
      type: IsarType.string,
    ),
    r'sleepDurationHours': PropertySchema(
      id: 7,
      name: r'sleepDurationHours',
      type: IsarType.double,
    ),
    r'uid': PropertySchema(
      id: 8,
      name: r'uid',
      type: IsarType.string,
    ),
    r'updatedAt': PropertySchema(
      id: 9,
      name: r'updatedAt',
      type: IsarType.dateTime,
    ),
    r'waterIntakeLiters': PropertySchema(
      id: 10,
      name: r'waterIntakeLiters',
      type: IsarType.double,
    )
  },
  estimateSize: _wellbeingLogModelEstimateSize,
  serialize: _wellbeingLogModelSerialize,
  deserialize: _wellbeingLogModelDeserialize,
  deserializeProp: _wellbeingLogModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'date': IndexSchema(
      id: -7552997827385218417,
      name: r'date',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'date',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'uid': IndexSchema(
      id: 8193695471701937315,
      name: r'uid',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'uid',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _wellbeingLogModelGetId,
  getLinks: _wellbeingLogModelGetLinks,
  attach: _wellbeingLogModelAttach,
  version: '3.1.0+1',
);

int _wellbeingLogModelEstimateSize(
  WellbeingLogModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.note;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.uid;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _wellbeingLogModelSerialize(
  WellbeingLogModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.date);
  writer.writeBool(offsets[1], object.isDeleted);
  writer.writeLong(offsets[2], object.mindfulMinutes);
  writer.writeBool(offsets[3], object.moodLogged);
  writer.writeLong(offsets[4], object.moodRating);
  writer.writeBool(offsets[5], object.needsSync);
  writer.writeString(offsets[6], object.note);
  writer.writeDouble(offsets[7], object.sleepDurationHours);
  writer.writeString(offsets[8], object.uid);
  writer.writeDateTime(offsets[9], object.updatedAt);
  writer.writeDouble(offsets[10], object.waterIntakeLiters);
}

WellbeingLogModel _wellbeingLogModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = WellbeingLogModel();
  object.date = reader.readDateTime(offsets[0]);
  object.id = id;
  object.isDeleted = reader.readBool(offsets[1]);
  object.mindfulMinutes = reader.readLong(offsets[2]);
  object.moodLogged = reader.readBoolOrNull(offsets[3]);
  object.moodRating = reader.readLong(offsets[4]);
  object.needsSync = reader.readBool(offsets[5]);
  object.note = reader.readStringOrNull(offsets[6]);
  object.sleepDurationHours = reader.readDouble(offsets[7]);
  object.uid = reader.readStringOrNull(offsets[8]);
  object.updatedAt = reader.readDateTimeOrNull(offsets[9]);
  object.waterIntakeLiters = reader.readDouble(offsets[10]);
  return object;
}

P _wellbeingLogModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readBool(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readBoolOrNull(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    case 5:
      return (reader.readBool(offset)) as P;
    case 6:
      return (reader.readStringOrNull(offset)) as P;
    case 7:
      return (reader.readDouble(offset)) as P;
    case 8:
      return (reader.readStringOrNull(offset)) as P;
    case 9:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 10:
      return (reader.readDouble(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _wellbeingLogModelGetId(WellbeingLogModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _wellbeingLogModelGetLinks(
    WellbeingLogModel object) {
  return [];
}

void _wellbeingLogModelAttach(
    IsarCollection<dynamic> col, Id id, WellbeingLogModel object) {
  object.id = id;
}

extension WellbeingLogModelQueryWhereSort
    on QueryBuilder<WellbeingLogModel, WellbeingLogModel, QWhere> {
  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterWhere> anyDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'date'),
      );
    });
  }
}

extension WellbeingLogModelQueryWhere
    on QueryBuilder<WellbeingLogModel, WellbeingLogModel, QWhereClause> {
  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterWhereClause>
      idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterWhereClause>
      idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterWhereClause>
      dateEqualTo(DateTime date) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'date',
        value: [date],
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterWhereClause>
      dateNotEqualTo(DateTime date) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'date',
              lower: [],
              upper: [date],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'date',
              lower: [date],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'date',
              lower: [date],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'date',
              lower: [],
              upper: [date],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterWhereClause>
      dateGreaterThan(
    DateTime date, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'date',
        lower: [date],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterWhereClause>
      dateLessThan(
    DateTime date, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'date',
        lower: [],
        upper: [date],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterWhereClause>
      dateBetween(
    DateTime lowerDate,
    DateTime upperDate, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'date',
        lower: [lowerDate],
        includeLower: includeLower,
        upper: [upperDate],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterWhereClause>
      uidIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'uid',
        value: [null],
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterWhereClause>
      uidIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'uid',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterWhereClause>
      uidEqualTo(String? uid) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'uid',
        value: [uid],
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterWhereClause>
      uidNotEqualTo(String? uid) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uid',
              lower: [],
              upper: [uid],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uid',
              lower: [uid],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uid',
              lower: [uid],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uid',
              lower: [],
              upper: [uid],
              includeUpper: false,
            ));
      }
    });
  }
}

extension WellbeingLogModelQueryFilter
    on QueryBuilder<WellbeingLogModel, WellbeingLogModel, QFilterCondition> {
  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      dateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      dateGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      dateLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      dateBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'date',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      isDeletedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isDeleted',
        value: value,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      mindfulMinutesEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'mindfulMinutes',
        value: value,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      mindfulMinutesGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'mindfulMinutes',
        value: value,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      mindfulMinutesLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'mindfulMinutes',
        value: value,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      mindfulMinutesBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'mindfulMinutes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      moodLoggedIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'moodLogged',
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      moodLoggedIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'moodLogged',
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      moodLoggedEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'moodLogged',
        value: value,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      moodRatingEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'moodRating',
        value: value,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      moodRatingGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'moodRating',
        value: value,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      moodRatingLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'moodRating',
        value: value,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      moodRatingBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'moodRating',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      needsSyncEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'needsSync',
        value: value,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      noteIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'note',
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      noteIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'note',
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      noteEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'note',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      noteGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'note',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      noteLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'note',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      noteBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'note',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      noteStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'note',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      noteEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'note',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      noteContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'note',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      noteMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'note',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      noteIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'note',
        value: '',
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      noteIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'note',
        value: '',
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      sleepDurationHoursEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sleepDurationHours',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      sleepDurationHoursGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sleepDurationHours',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      sleepDurationHoursLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sleepDurationHours',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      sleepDurationHoursBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sleepDurationHours',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      uidIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'uid',
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      uidIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'uid',
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      uidEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'uid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      uidGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'uid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      uidLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'uid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      uidBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'uid',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      uidStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'uid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      uidEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'uid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      uidContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'uid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      uidMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'uid',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      uidIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'uid',
        value: '',
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      uidIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'uid',
        value: '',
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      updatedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'updatedAt',
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      updatedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'updatedAt',
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      updatedAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      updatedAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      updatedAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      updatedAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'updatedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      waterIntakeLitersEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'waterIntakeLiters',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      waterIntakeLitersGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'waterIntakeLiters',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      waterIntakeLitersLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'waterIntakeLiters',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterFilterCondition>
      waterIntakeLitersBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'waterIntakeLiters',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }
}

extension WellbeingLogModelQueryObject
    on QueryBuilder<WellbeingLogModel, WellbeingLogModel, QFilterCondition> {}

extension WellbeingLogModelQueryLinks
    on QueryBuilder<WellbeingLogModel, WellbeingLogModel, QFilterCondition> {}

extension WellbeingLogModelQuerySortBy
    on QueryBuilder<WellbeingLogModel, WellbeingLogModel, QSortBy> {
  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByIsDeleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDeleted', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByIsDeletedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDeleted', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByMindfulMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mindfulMinutes', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByMindfulMinutesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mindfulMinutes', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByMoodLogged() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moodLogged', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByMoodLoggedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moodLogged', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByMoodRating() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moodRating', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByMoodRatingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moodRating', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByNeedsSync() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'needsSync', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByNeedsSyncDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'needsSync', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByNote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByNoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortBySleepDurationHours() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sleepDurationHours', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortBySleepDurationHoursDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sleepDurationHours', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy> sortByUid() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByUidDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByWaterIntakeLiters() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'waterIntakeLiters', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      sortByWaterIntakeLitersDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'waterIntakeLiters', Sort.desc);
    });
  }
}

extension WellbeingLogModelQuerySortThenBy
    on QueryBuilder<WellbeingLogModel, WellbeingLogModel, QSortThenBy> {
  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByIsDeleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDeleted', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByIsDeletedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDeleted', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByMindfulMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mindfulMinutes', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByMindfulMinutesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mindfulMinutes', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByMoodLogged() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moodLogged', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByMoodLoggedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moodLogged', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByMoodRating() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moodRating', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByMoodRatingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moodRating', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByNeedsSync() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'needsSync', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByNeedsSyncDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'needsSync', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByNote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByNoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenBySleepDurationHours() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sleepDurationHours', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenBySleepDurationHoursDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sleepDurationHours', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy> thenByUid() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByUidDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uid', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByWaterIntakeLiters() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'waterIntakeLiters', Sort.asc);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QAfterSortBy>
      thenByWaterIntakeLitersDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'waterIntakeLiters', Sort.desc);
    });
  }
}

extension WellbeingLogModelQueryWhereDistinct
    on QueryBuilder<WellbeingLogModel, WellbeingLogModel, QDistinct> {
  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QDistinct>
      distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'date');
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QDistinct>
      distinctByIsDeleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isDeleted');
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QDistinct>
      distinctByMindfulMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'mindfulMinutes');
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QDistinct>
      distinctByMoodLogged() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'moodLogged');
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QDistinct>
      distinctByMoodRating() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'moodRating');
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QDistinct>
      distinctByNeedsSync() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'needsSync');
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QDistinct> distinctByNote(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'note', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QDistinct>
      distinctBySleepDurationHours() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sleepDurationHours');
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QDistinct> distinctByUid(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'uid', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QDistinct>
      distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }

  QueryBuilder<WellbeingLogModel, WellbeingLogModel, QDistinct>
      distinctByWaterIntakeLiters() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'waterIntakeLiters');
    });
  }
}

extension WellbeingLogModelQueryProperty
    on QueryBuilder<WellbeingLogModel, WellbeingLogModel, QQueryProperty> {
  QueryBuilder<WellbeingLogModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<WellbeingLogModel, DateTime, QQueryOperations> dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'date');
    });
  }

  QueryBuilder<WellbeingLogModel, bool, QQueryOperations> isDeletedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isDeleted');
    });
  }

  QueryBuilder<WellbeingLogModel, int, QQueryOperations>
      mindfulMinutesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'mindfulMinutes');
    });
  }

  QueryBuilder<WellbeingLogModel, bool?, QQueryOperations>
      moodLoggedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'moodLogged');
    });
  }

  QueryBuilder<WellbeingLogModel, int, QQueryOperations> moodRatingProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'moodRating');
    });
  }

  QueryBuilder<WellbeingLogModel, bool, QQueryOperations> needsSyncProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'needsSync');
    });
  }

  QueryBuilder<WellbeingLogModel, String?, QQueryOperations> noteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'note');
    });
  }

  QueryBuilder<WellbeingLogModel, double, QQueryOperations>
      sleepDurationHoursProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sleepDurationHours');
    });
  }

  QueryBuilder<WellbeingLogModel, String?, QQueryOperations> uidProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'uid');
    });
  }

  QueryBuilder<WellbeingLogModel, DateTime?, QQueryOperations>
      updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }

  QueryBuilder<WellbeingLogModel, double, QQueryOperations>
      waterIntakeLitersProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'waterIntakeLiters');
    });
  }
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gamification_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetGamificationModelCollection on Isar {
  IsarCollection<GamificationModel> get gamificationModels => this.collection();
}

const GamificationModelSchema = CollectionSchema(
  name: r'GamificationModel',
  id: -313084432418505910,
  properties: {
    r'claimedAchievementIds': PropertySchema(
      id: 0,
      name: r'claimedAchievementIds',
      type: IsarType.stringList,
    ),
    r'coins': PropertySchema(
      id: 1,
      name: r'coins',
      type: IsarType.long,
    ),
    r'focusStreak': PropertySchema(
      id: 2,
      name: r'focusStreak',
      type: IsarType.long,
    ),
    r'habitStreak': PropertySchema(
      id: 3,
      name: r'habitStreak',
      type: IsarType.long,
    ),
    r'lastCheckInDate': PropertySchema(
      id: 4,
      name: r'lastCheckInDate',
      type: IsarType.dateTime,
    ),
    r'lastFocusDay': PropertySchema(
      id: 5,
      name: r'lastFocusDay',
      type: IsarType.dateTime,
    ),
    r'lastHabitDay': PropertySchema(
      id: 6,
      name: r'lastHabitDay',
      type: IsarType.dateTime,
    ),
    r'level': PropertySchema(
      id: 7,
      name: r'level',
      type: IsarType.long,
    ),
    r'ownedRewards': PropertySchema(
      id: 8,
      name: r'ownedRewards',
      type: IsarType.stringList,
    ),
    r'rewardDay': PropertySchema(
      id: 9,
      name: r'rewardDay',
      type: IsarType.string,
    ),
    r'rewardedToday': PropertySchema(
      id: 10,
      name: r'rewardedToday',
      type: IsarType.stringList,
    ),
    r'streakFreezes': PropertySchema(
      id: 11,
      name: r'streakFreezes',
      type: IsarType.long,
    ),
    r'xp': PropertySchema(
      id: 12,
      name: r'xp',
      type: IsarType.long,
    )
  },
  estimateSize: _gamificationModelEstimateSize,
  serialize: _gamificationModelSerialize,
  deserialize: _gamificationModelDeserialize,
  deserializeProp: _gamificationModelDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _gamificationModelGetId,
  getLinks: _gamificationModelGetLinks,
  attach: _gamificationModelAttach,
  version: '3.1.0+1',
);

int _gamificationModelEstimateSize(
  GamificationModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final list = object.claimedAchievementIds;
    if (list != null) {
      bytesCount += 3 + list.length * 3;
      {
        for (var i = 0; i < list.length; i++) {
          final value = list[i];
          bytesCount += value.length * 3;
        }
      }
    }
  }
  {
    final list = object.ownedRewards;
    if (list != null) {
      bytesCount += 3 + list.length * 3;
      {
        for (var i = 0; i < list.length; i++) {
          final value = list[i];
          bytesCount += value.length * 3;
        }
      }
    }
  }
  {
    final value = object.rewardDay;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final list = object.rewardedToday;
    if (list != null) {
      bytesCount += 3 + list.length * 3;
      {
        for (var i = 0; i < list.length; i++) {
          final value = list[i];
          bytesCount += value.length * 3;
        }
      }
    }
  }
  return bytesCount;
}

void _gamificationModelSerialize(
  GamificationModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeStringList(offsets[0], object.claimedAchievementIds);
  writer.writeLong(offsets[1], object.coins);
  writer.writeLong(offsets[2], object.focusStreak);
  writer.writeLong(offsets[3], object.habitStreak);
  writer.writeDateTime(offsets[4], object.lastCheckInDate);
  writer.writeDateTime(offsets[5], object.lastFocusDay);
  writer.writeDateTime(offsets[6], object.lastHabitDay);
  writer.writeLong(offsets[7], object.level);
  writer.writeStringList(offsets[8], object.ownedRewards);
  writer.writeString(offsets[9], object.rewardDay);
  writer.writeStringList(offsets[10], object.rewardedToday);
  writer.writeLong(offsets[11], object.streakFreezes);
  writer.writeLong(offsets[12], object.xp);
}

GamificationModel _gamificationModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = GamificationModel();
  object.claimedAchievementIds = reader.readStringList(offsets[0]);
  object.coins = reader.readLong(offsets[1]);
  object.focusStreak = reader.readLong(offsets[2]);
  object.habitStreak = reader.readLong(offsets[3]);
  object.id = id;
  object.lastCheckInDate = reader.readDateTimeOrNull(offsets[4]);
  object.lastFocusDay = reader.readDateTimeOrNull(offsets[5]);
  object.lastHabitDay = reader.readDateTimeOrNull(offsets[6]);
  object.level = reader.readLong(offsets[7]);
  object.ownedRewards = reader.readStringList(offsets[8]);
  object.rewardDay = reader.readStringOrNull(offsets[9]);
  object.rewardedToday = reader.readStringList(offsets[10]);
  object.streakFreezes = reader.readLongOrNull(offsets[11]);
  object.xp = reader.readLong(offsets[12]);
  return object;
}

P _gamificationModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringList(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    case 4:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 5:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 6:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 7:
      return (reader.readLong(offset)) as P;
    case 8:
      return (reader.readStringList(offset)) as P;
    case 9:
      return (reader.readStringOrNull(offset)) as P;
    case 10:
      return (reader.readStringList(offset)) as P;
    case 11:
      return (reader.readLongOrNull(offset)) as P;
    case 12:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _gamificationModelGetId(GamificationModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _gamificationModelGetLinks(
    GamificationModel object) {
  return [];
}

void _gamificationModelAttach(
    IsarCollection<dynamic> col, Id id, GamificationModel object) {
  object.id = id;
}

extension GamificationModelQueryWhereSort
    on QueryBuilder<GamificationModel, GamificationModel, QWhere> {
  QueryBuilder<GamificationModel, GamificationModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension GamificationModelQueryWhere
    on QueryBuilder<GamificationModel, GamificationModel, QWhereClause> {
  QueryBuilder<GamificationModel, GamificationModel, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterWhereClause>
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

  QueryBuilder<GamificationModel, GamificationModel, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterWhereClause>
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
}

extension GamificationModelQueryFilter
    on QueryBuilder<GamificationModel, GamificationModel, QFilterCondition> {
  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      claimedAchievementIdsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'claimedAchievementIds',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      claimedAchievementIdsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'claimedAchievementIds',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      claimedAchievementIdsElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'claimedAchievementIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      claimedAchievementIdsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'claimedAchievementIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      claimedAchievementIdsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'claimedAchievementIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      claimedAchievementIdsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'claimedAchievementIds',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      claimedAchievementIdsElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'claimedAchievementIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      claimedAchievementIdsElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'claimedAchievementIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      claimedAchievementIdsElementContains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'claimedAchievementIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      claimedAchievementIdsElementMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'claimedAchievementIds',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      claimedAchievementIdsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'claimedAchievementIds',
        value: '',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      claimedAchievementIdsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'claimedAchievementIds',
        value: '',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      claimedAchievementIdsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'claimedAchievementIds',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      claimedAchievementIdsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'claimedAchievementIds',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      claimedAchievementIdsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'claimedAchievementIds',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      claimedAchievementIdsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'claimedAchievementIds',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      claimedAchievementIdsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'claimedAchievementIds',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      claimedAchievementIdsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'claimedAchievementIds',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      coinsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'coins',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      coinsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'coins',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      coinsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'coins',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      coinsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'coins',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      focusStreakEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'focusStreak',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      focusStreakGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'focusStreak',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      focusStreakLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'focusStreak',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      focusStreakBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'focusStreak',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      habitStreakEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'habitStreak',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      habitStreakGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'habitStreak',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      habitStreakLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'habitStreak',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      habitStreakBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'habitStreak',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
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

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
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

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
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

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      lastCheckInDateIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'lastCheckInDate',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      lastCheckInDateIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'lastCheckInDate',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      lastCheckInDateEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastCheckInDate',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      lastCheckInDateGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastCheckInDate',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      lastCheckInDateLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastCheckInDate',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      lastCheckInDateBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastCheckInDate',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      lastFocusDayIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'lastFocusDay',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      lastFocusDayIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'lastFocusDay',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      lastFocusDayEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastFocusDay',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      lastFocusDayGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastFocusDay',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      lastFocusDayLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastFocusDay',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      lastFocusDayBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastFocusDay',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      lastHabitDayIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'lastHabitDay',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      lastHabitDayIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'lastHabitDay',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      lastHabitDayEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastHabitDay',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      lastHabitDayGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastHabitDay',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      lastHabitDayLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastHabitDay',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      lastHabitDayBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastHabitDay',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      levelEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'level',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      levelGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'level',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      levelLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'level',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      levelBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'level',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      ownedRewardsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'ownedRewards',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      ownedRewardsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'ownedRewards',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      ownedRewardsElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ownedRewards',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      ownedRewardsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'ownedRewards',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      ownedRewardsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'ownedRewards',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      ownedRewardsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'ownedRewards',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      ownedRewardsElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'ownedRewards',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      ownedRewardsElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'ownedRewards',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      ownedRewardsElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'ownedRewards',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      ownedRewardsElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'ownedRewards',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      ownedRewardsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ownedRewards',
        value: '',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      ownedRewardsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'ownedRewards',
        value: '',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      ownedRewardsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'ownedRewards',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      ownedRewardsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'ownedRewards',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      ownedRewardsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'ownedRewards',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      ownedRewardsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'ownedRewards',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      ownedRewardsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'ownedRewards',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      ownedRewardsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'ownedRewards',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardDayIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'rewardDay',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardDayIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'rewardDay',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardDayEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'rewardDay',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardDayGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'rewardDay',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardDayLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'rewardDay',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardDayBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'rewardDay',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardDayStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'rewardDay',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardDayEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'rewardDay',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardDayContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'rewardDay',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardDayMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'rewardDay',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardDayIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'rewardDay',
        value: '',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardDayIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'rewardDay',
        value: '',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardedTodayIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'rewardedToday',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardedTodayIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'rewardedToday',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardedTodayElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'rewardedToday',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardedTodayElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'rewardedToday',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardedTodayElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'rewardedToday',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardedTodayElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'rewardedToday',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardedTodayElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'rewardedToday',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardedTodayElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'rewardedToday',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardedTodayElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'rewardedToday',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardedTodayElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'rewardedToday',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardedTodayElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'rewardedToday',
        value: '',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardedTodayElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'rewardedToday',
        value: '',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardedTodayLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rewardedToday',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardedTodayIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rewardedToday',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardedTodayIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rewardedToday',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardedTodayLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rewardedToday',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardedTodayLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rewardedToday',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      rewardedTodayLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rewardedToday',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      streakFreezesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'streakFreezes',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      streakFreezesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'streakFreezes',
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      streakFreezesEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'streakFreezes',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      streakFreezesGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'streakFreezes',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      streakFreezesLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'streakFreezes',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      streakFreezesBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'streakFreezes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      xpEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'xp',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      xpGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'xp',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      xpLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'xp',
        value: value,
      ));
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterFilterCondition>
      xpBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'xp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension GamificationModelQueryObject
    on QueryBuilder<GamificationModel, GamificationModel, QFilterCondition> {}

extension GamificationModelQueryLinks
    on QueryBuilder<GamificationModel, GamificationModel, QFilterCondition> {}

extension GamificationModelQuerySortBy
    on QueryBuilder<GamificationModel, GamificationModel, QSortBy> {
  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByCoins() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coins', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByCoinsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coins', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByFocusStreak() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'focusStreak', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByFocusStreakDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'focusStreak', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByHabitStreak() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'habitStreak', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByHabitStreakDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'habitStreak', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByLastCheckInDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastCheckInDate', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByLastCheckInDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastCheckInDate', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByLastFocusDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastFocusDay', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByLastFocusDayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastFocusDay', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByLastHabitDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastHabitDay', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByLastHabitDayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastHabitDay', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByLevel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'level', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByLevelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'level', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByRewardDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rewardDay', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByRewardDayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rewardDay', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByStreakFreezes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'streakFreezes', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByStreakFreezesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'streakFreezes', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy> sortByXp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xp', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      sortByXpDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xp', Sort.desc);
    });
  }
}

extension GamificationModelQuerySortThenBy
    on QueryBuilder<GamificationModel, GamificationModel, QSortThenBy> {
  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByCoins() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coins', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByCoinsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coins', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByFocusStreak() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'focusStreak', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByFocusStreakDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'focusStreak', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByHabitStreak() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'habitStreak', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByHabitStreakDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'habitStreak', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByLastCheckInDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastCheckInDate', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByLastCheckInDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastCheckInDate', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByLastFocusDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastFocusDay', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByLastFocusDayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastFocusDay', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByLastHabitDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastHabitDay', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByLastHabitDayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastHabitDay', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByLevel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'level', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByLevelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'level', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByRewardDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rewardDay', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByRewardDayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rewardDay', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByStreakFreezes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'streakFreezes', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByStreakFreezesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'streakFreezes', Sort.desc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy> thenByXp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xp', Sort.asc);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QAfterSortBy>
      thenByXpDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xp', Sort.desc);
    });
  }
}

extension GamificationModelQueryWhereDistinct
    on QueryBuilder<GamificationModel, GamificationModel, QDistinct> {
  QueryBuilder<GamificationModel, GamificationModel, QDistinct>
      distinctByClaimedAchievementIds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'claimedAchievementIds');
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QDistinct>
      distinctByCoins() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'coins');
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QDistinct>
      distinctByFocusStreak() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'focusStreak');
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QDistinct>
      distinctByHabitStreak() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'habitStreak');
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QDistinct>
      distinctByLastCheckInDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastCheckInDate');
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QDistinct>
      distinctByLastFocusDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastFocusDay');
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QDistinct>
      distinctByLastHabitDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastHabitDay');
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QDistinct>
      distinctByLevel() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'level');
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QDistinct>
      distinctByOwnedRewards() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ownedRewards');
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QDistinct>
      distinctByRewardDay({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rewardDay', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QDistinct>
      distinctByRewardedToday() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rewardedToday');
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QDistinct>
      distinctByStreakFreezes() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'streakFreezes');
    });
  }

  QueryBuilder<GamificationModel, GamificationModel, QDistinct> distinctByXp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'xp');
    });
  }
}

extension GamificationModelQueryProperty
    on QueryBuilder<GamificationModel, GamificationModel, QQueryProperty> {
  QueryBuilder<GamificationModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<GamificationModel, List<String>?, QQueryOperations>
      claimedAchievementIdsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'claimedAchievementIds');
    });
  }

  QueryBuilder<GamificationModel, int, QQueryOperations> coinsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'coins');
    });
  }

  QueryBuilder<GamificationModel, int, QQueryOperations> focusStreakProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'focusStreak');
    });
  }

  QueryBuilder<GamificationModel, int, QQueryOperations> habitStreakProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'habitStreak');
    });
  }

  QueryBuilder<GamificationModel, DateTime?, QQueryOperations>
      lastCheckInDateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastCheckInDate');
    });
  }

  QueryBuilder<GamificationModel, DateTime?, QQueryOperations>
      lastFocusDayProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastFocusDay');
    });
  }

  QueryBuilder<GamificationModel, DateTime?, QQueryOperations>
      lastHabitDayProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastHabitDay');
    });
  }

  QueryBuilder<GamificationModel, int, QQueryOperations> levelProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'level');
    });
  }

  QueryBuilder<GamificationModel, List<String>?, QQueryOperations>
      ownedRewardsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ownedRewards');
    });
  }

  QueryBuilder<GamificationModel, String?, QQueryOperations>
      rewardDayProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rewardDay');
    });
  }

  QueryBuilder<GamificationModel, List<String>?, QQueryOperations>
      rewardedTodayProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rewardedToday');
    });
  }

  QueryBuilder<GamificationModel, int?, QQueryOperations>
      streakFreezesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'streakFreezes');
    });
  }

  QueryBuilder<GamificationModel, int, QQueryOperations> xpProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'xp');
    });
  }
}

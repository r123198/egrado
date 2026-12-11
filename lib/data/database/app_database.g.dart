// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SchoolClassesTable extends SchoolClasses
    with TableInfo<$SchoolClassesTable, ClassRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SchoolClassesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _gradingPolicyMeta = const VerificationMeta(
    'gradingPolicy',
  );
  @override
  late final GeneratedColumn<String> gradingPolicy = GeneratedColumn<String>(
    'grading_policy',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subjectGroupMeta = const VerificationMeta(
    'subjectGroup',
  );
  @override
  late final GeneratedColumn<String> subjectGroup = GeneratedColumn<String>(
    'subject_group',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customSchemeMeta = const VerificationMeta(
    'customScheme',
  );
  @override
  late final GeneratedColumn<String> customScheme = GeneratedColumn<String>(
    'custom_scheme',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openPeriodsMeta = const VerificationMeta(
    'openPeriods',
  );
  @override
  late final GeneratedColumn<int> openPeriods = GeneratedColumn<int>(
    'open_periods',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _subjectMeta = const VerificationMeta(
    'subject',
  );
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sectionMeta = const VerificationMeta(
    'section',
  );
  @override
  late final GeneratedColumn<String> section = GeneratedColumn<String>(
    'section',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gradeLevelMeta = const VerificationMeta(
    'gradeLevel',
  );
  @override
  late final GeneratedColumn<String> gradeLevel = GeneratedColumn<String>(
    'grade_level',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    createdAt,
    gradingPolicy,
    subjectGroup,
    customScheme,
    openPeriods,
    subject,
    section,
    gradeLevel,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'school_classes';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClassRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('grading_policy')) {
      context.handle(
        _gradingPolicyMeta,
        gradingPolicy.isAcceptableOrUnknown(
          data['grading_policy']!,
          _gradingPolicyMeta,
        ),
      );
    }
    if (data.containsKey('subject_group')) {
      context.handle(
        _subjectGroupMeta,
        subjectGroup.isAcceptableOrUnknown(
          data['subject_group']!,
          _subjectGroupMeta,
        ),
      );
    }
    if (data.containsKey('custom_scheme')) {
      context.handle(
        _customSchemeMeta,
        customScheme.isAcceptableOrUnknown(
          data['custom_scheme']!,
          _customSchemeMeta,
        ),
      );
    }
    if (data.containsKey('open_periods')) {
      context.handle(
        _openPeriodsMeta,
        openPeriods.isAcceptableOrUnknown(
          data['open_periods']!,
          _openPeriodsMeta,
        ),
      );
    }
    if (data.containsKey('subject')) {
      context.handle(
        _subjectMeta,
        subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta),
      );
    }
    if (data.containsKey('section')) {
      context.handle(
        _sectionMeta,
        section.isAcceptableOrUnknown(data['section']!, _sectionMeta),
      );
    }
    if (data.containsKey('grade_level')) {
      context.handle(
        _gradeLevelMeta,
        gradeLevel.isAcceptableOrUnknown(data['grade_level']!, _gradeLevelMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClassRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClassRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      gradingPolicy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grading_policy'],
      ),
      subjectGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_group'],
      ),
      customScheme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_scheme'],
      ),
      openPeriods: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}open_periods'],
      )!,
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      ),
      section: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section'],
      ),
      gradeLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade_level'],
      ),
    );
  }

  @override
  $SchoolClassesTable createAlias(String alias) {
    return $SchoolClassesTable(attachedDatabase, alias);
  }
}

class ClassRow extends DataClass implements Insertable<ClassRow> {
  final String id;
  final String name;
  final DateTime createdAt;

  /// DepEd grading policy id (see `kGradingPolicies`); null = current one.
  final String? gradingPolicy;

  /// Subject group id inside the policy; null = not chosen yet.
  final String? subjectGroup;

  /// The teacher's own grading scheme as JSON (`GradingScheme.toJson`);
  /// null = the DepEd policy and subject above.
  final String? customScheme;

  /// How many grading periods the teacher has started (Term 1, then
  /// Term 2 once they add it). Periods with work in them show anyway.
  final int openPeriods;

  /// The learning area or college course ("Mathematics", "NCM 107");
  /// null on a class saved before classes had parts ([name] says it all).
  final String? subject;

  /// The DepEd section or college block ("Sampaguita", "BSN 2G").
  final String? section;

  /// The DepEd grade level (`GradeLevel.name`); null for college.
  final String? gradeLevel;
  const ClassRow({
    required this.id,
    required this.name,
    required this.createdAt,
    this.gradingPolicy,
    this.subjectGroup,
    this.customScheme,
    required this.openPeriods,
    this.subject,
    this.section,
    this.gradeLevel,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || gradingPolicy != null) {
      map['grading_policy'] = Variable<String>(gradingPolicy);
    }
    if (!nullToAbsent || subjectGroup != null) {
      map['subject_group'] = Variable<String>(subjectGroup);
    }
    if (!nullToAbsent || customScheme != null) {
      map['custom_scheme'] = Variable<String>(customScheme);
    }
    map['open_periods'] = Variable<int>(openPeriods);
    if (!nullToAbsent || subject != null) {
      map['subject'] = Variable<String>(subject);
    }
    if (!nullToAbsent || section != null) {
      map['section'] = Variable<String>(section);
    }
    if (!nullToAbsent || gradeLevel != null) {
      map['grade_level'] = Variable<String>(gradeLevel);
    }
    return map;
  }

  SchoolClassesCompanion toCompanion(bool nullToAbsent) {
    return SchoolClassesCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
      gradingPolicy: gradingPolicy == null && nullToAbsent
          ? const Value.absent()
          : Value(gradingPolicy),
      subjectGroup: subjectGroup == null && nullToAbsent
          ? const Value.absent()
          : Value(subjectGroup),
      customScheme: customScheme == null && nullToAbsent
          ? const Value.absent()
          : Value(customScheme),
      openPeriods: Value(openPeriods),
      subject: subject == null && nullToAbsent
          ? const Value.absent()
          : Value(subject),
      section: section == null && nullToAbsent
          ? const Value.absent()
          : Value(section),
      gradeLevel: gradeLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(gradeLevel),
    );
  }

  factory ClassRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClassRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      gradingPolicy: serializer.fromJson<String?>(json['gradingPolicy']),
      subjectGroup: serializer.fromJson<String?>(json['subjectGroup']),
      customScheme: serializer.fromJson<String?>(json['customScheme']),
      openPeriods: serializer.fromJson<int>(json['openPeriods']),
      subject: serializer.fromJson<String?>(json['subject']),
      section: serializer.fromJson<String?>(json['section']),
      gradeLevel: serializer.fromJson<String?>(json['gradeLevel']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'gradingPolicy': serializer.toJson<String?>(gradingPolicy),
      'subjectGroup': serializer.toJson<String?>(subjectGroup),
      'customScheme': serializer.toJson<String?>(customScheme),
      'openPeriods': serializer.toJson<int>(openPeriods),
      'subject': serializer.toJson<String?>(subject),
      'section': serializer.toJson<String?>(section),
      'gradeLevel': serializer.toJson<String?>(gradeLevel),
    };
  }

  ClassRow copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    Value<String?> gradingPolicy = const Value.absent(),
    Value<String?> subjectGroup = const Value.absent(),
    Value<String?> customScheme = const Value.absent(),
    int? openPeriods,
    Value<String?> subject = const Value.absent(),
    Value<String?> section = const Value.absent(),
    Value<String?> gradeLevel = const Value.absent(),
  }) => ClassRow(
    id: id ?? this.id,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
    gradingPolicy: gradingPolicy.present
        ? gradingPolicy.value
        : this.gradingPolicy,
    subjectGroup: subjectGroup.present ? subjectGroup.value : this.subjectGroup,
    customScheme: customScheme.present ? customScheme.value : this.customScheme,
    openPeriods: openPeriods ?? this.openPeriods,
    subject: subject.present ? subject.value : this.subject,
    section: section.present ? section.value : this.section,
    gradeLevel: gradeLevel.present ? gradeLevel.value : this.gradeLevel,
  );
  ClassRow copyWithCompanion(SchoolClassesCompanion data) {
    return ClassRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      gradingPolicy: data.gradingPolicy.present
          ? data.gradingPolicy.value
          : this.gradingPolicy,
      subjectGroup: data.subjectGroup.present
          ? data.subjectGroup.value
          : this.subjectGroup,
      customScheme: data.customScheme.present
          ? data.customScheme.value
          : this.customScheme,
      openPeriods: data.openPeriods.present
          ? data.openPeriods.value
          : this.openPeriods,
      subject: data.subject.present ? data.subject.value : this.subject,
      section: data.section.present ? data.section.value : this.section,
      gradeLevel: data.gradeLevel.present
          ? data.gradeLevel.value
          : this.gradeLevel,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClassRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('gradingPolicy: $gradingPolicy, ')
          ..write('subjectGroup: $subjectGroup, ')
          ..write('customScheme: $customScheme, ')
          ..write('openPeriods: $openPeriods, ')
          ..write('subject: $subject, ')
          ..write('section: $section, ')
          ..write('gradeLevel: $gradeLevel')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    createdAt,
    gradingPolicy,
    subjectGroup,
    customScheme,
    openPeriods,
    subject,
    section,
    gradeLevel,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClassRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt &&
          other.gradingPolicy == this.gradingPolicy &&
          other.subjectGroup == this.subjectGroup &&
          other.customScheme == this.customScheme &&
          other.openPeriods == this.openPeriods &&
          other.subject == this.subject &&
          other.section == this.section &&
          other.gradeLevel == this.gradeLevel);
}

class SchoolClassesCompanion extends UpdateCompanion<ClassRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<String?> gradingPolicy;
  final Value<String?> subjectGroup;
  final Value<String?> customScheme;
  final Value<int> openPeriods;
  final Value<String?> subject;
  final Value<String?> section;
  final Value<String?> gradeLevel;
  final Value<int> rowid;
  const SchoolClassesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.gradingPolicy = const Value.absent(),
    this.subjectGroup = const Value.absent(),
    this.customScheme = const Value.absent(),
    this.openPeriods = const Value.absent(),
    this.subject = const Value.absent(),
    this.section = const Value.absent(),
    this.gradeLevel = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SchoolClassesCompanion.insert({
    required String id,
    required String name,
    required DateTime createdAt,
    this.gradingPolicy = const Value.absent(),
    this.subjectGroup = const Value.absent(),
    this.customScheme = const Value.absent(),
    this.openPeriods = const Value.absent(),
    this.subject = const Value.absent(),
    this.section = const Value.absent(),
    this.gradeLevel = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<ClassRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<String>? gradingPolicy,
    Expression<String>? subjectGroup,
    Expression<String>? customScheme,
    Expression<int>? openPeriods,
    Expression<String>? subject,
    Expression<String>? section,
    Expression<String>? gradeLevel,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (gradingPolicy != null) 'grading_policy': gradingPolicy,
      if (subjectGroup != null) 'subject_group': subjectGroup,
      if (customScheme != null) 'custom_scheme': customScheme,
      if (openPeriods != null) 'open_periods': openPeriods,
      if (subject != null) 'subject': subject,
      if (section != null) 'section': section,
      if (gradeLevel != null) 'grade_level': gradeLevel,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SchoolClassesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<String?>? gradingPolicy,
    Value<String?>? subjectGroup,
    Value<String?>? customScheme,
    Value<int>? openPeriods,
    Value<String?>? subject,
    Value<String?>? section,
    Value<String?>? gradeLevel,
    Value<int>? rowid,
  }) {
    return SchoolClassesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      gradingPolicy: gradingPolicy ?? this.gradingPolicy,
      subjectGroup: subjectGroup ?? this.subjectGroup,
      customScheme: customScheme ?? this.customScheme,
      openPeriods: openPeriods ?? this.openPeriods,
      subject: subject ?? this.subject,
      section: section ?? this.section,
      gradeLevel: gradeLevel ?? this.gradeLevel,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (gradingPolicy.present) {
      map['grading_policy'] = Variable<String>(gradingPolicy.value);
    }
    if (subjectGroup.present) {
      map['subject_group'] = Variable<String>(subjectGroup.value);
    }
    if (customScheme.present) {
      map['custom_scheme'] = Variable<String>(customScheme.value);
    }
    if (openPeriods.present) {
      map['open_periods'] = Variable<int>(openPeriods.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (section.present) {
      map['section'] = Variable<String>(section.value);
    }
    if (gradeLevel.present) {
      map['grade_level'] = Variable<String>(gradeLevel.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SchoolClassesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('gradingPolicy: $gradingPolicy, ')
          ..write('subjectGroup: $subjectGroup, ')
          ..write('customScheme: $customScheme, ')
          ..write('openPeriods: $openPeriods, ')
          ..write('subject: $subject, ')
          ..write('section: $section, ')
          ..write('gradeLevel: $gradeLevel, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StudentsTable extends Students
    with TableInfo<$StudentsTable, StudentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _classIdMeta = const VerificationMeta(
    'classId',
  );
  @override
  late final GeneratedColumn<String> classId = GeneratedColumn<String>(
    'class_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES school_classes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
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
  static const VerificationMeta _accessCodeMeta = const VerificationMeta(
    'accessCode',
  );
  @override
  late final GeneratedColumn<String> accessCode = GeneratedColumn<String>(
    'access_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<String> studentId = GeneratedColumn<String>(
    'student_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    classId,
    number,
    name,
    accessCode,
    studentId,
    email,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'students';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    } else if (isInserting) {
      context.missing(_classIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('access_code')) {
      context.handle(
        _accessCodeMeta,
        accessCode.isAcceptableOrUnknown(data['access_code']!, _accessCodeMeta),
      );
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {classId, number};
  @override
  StudentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudentRow(
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      accessCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}access_code'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}student_id'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
    );
  }

  @override
  $StudentsTable createAlias(String alias) {
    return $StudentsTable(attachedDatabase, alias);
  }
}

class StudentRow extends DataClass implements Insertable<StudentRow> {
  final String classId;

  /// The number shaded on the answer sheet (1–99), unique within a class.
  final int number;
  final String name;

  /// The student's code for the results page, unique within the class.
  /// The default only exists so the column can be added to old databases;
  /// the upgrade then gives every student a real code.
  final String accessCode;

  /// The school's ID for the student; null until the teacher saves it.
  final String? studentId;

  /// Where to email the student their results link.
  final String? email;
  const StudentRow({
    required this.classId,
    required this.number,
    required this.name,
    required this.accessCode,
    this.studentId,
    this.email,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['class_id'] = Variable<String>(classId);
    map['number'] = Variable<int>(number);
    map['name'] = Variable<String>(name);
    map['access_code'] = Variable<String>(accessCode);
    if (!nullToAbsent || studentId != null) {
      map['student_id'] = Variable<String>(studentId);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    return map;
  }

  StudentsCompanion toCompanion(bool nullToAbsent) {
    return StudentsCompanion(
      classId: Value(classId),
      number: Value(number),
      name: Value(name),
      accessCode: Value(accessCode),
      studentId: studentId == null && nullToAbsent
          ? const Value.absent()
          : Value(studentId),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
    );
  }

  factory StudentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudentRow(
      classId: serializer.fromJson<String>(json['classId']),
      number: serializer.fromJson<int>(json['number']),
      name: serializer.fromJson<String>(json['name']),
      accessCode: serializer.fromJson<String>(json['accessCode']),
      studentId: serializer.fromJson<String?>(json['studentId']),
      email: serializer.fromJson<String?>(json['email']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'classId': serializer.toJson<String>(classId),
      'number': serializer.toJson<int>(number),
      'name': serializer.toJson<String>(name),
      'accessCode': serializer.toJson<String>(accessCode),
      'studentId': serializer.toJson<String?>(studentId),
      'email': serializer.toJson<String?>(email),
    };
  }

  StudentRow copyWith({
    String? classId,
    int? number,
    String? name,
    String? accessCode,
    Value<String?> studentId = const Value.absent(),
    Value<String?> email = const Value.absent(),
  }) => StudentRow(
    classId: classId ?? this.classId,
    number: number ?? this.number,
    name: name ?? this.name,
    accessCode: accessCode ?? this.accessCode,
    studentId: studentId.present ? studentId.value : this.studentId,
    email: email.present ? email.value : this.email,
  );
  StudentRow copyWithCompanion(StudentsCompanion data) {
    return StudentRow(
      classId: data.classId.present ? data.classId.value : this.classId,
      number: data.number.present ? data.number.value : this.number,
      name: data.name.present ? data.name.value : this.name,
      accessCode: data.accessCode.present
          ? data.accessCode.value
          : this.accessCode,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      email: data.email.present ? data.email.value : this.email,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudentRow(')
          ..write('classId: $classId, ')
          ..write('number: $number, ')
          ..write('name: $name, ')
          ..write('accessCode: $accessCode, ')
          ..write('studentId: $studentId, ')
          ..write('email: $email')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(classId, number, name, accessCode, studentId, email);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudentRow &&
          other.classId == this.classId &&
          other.number == this.number &&
          other.name == this.name &&
          other.accessCode == this.accessCode &&
          other.studentId == this.studentId &&
          other.email == this.email);
}

class StudentsCompanion extends UpdateCompanion<StudentRow> {
  final Value<String> classId;
  final Value<int> number;
  final Value<String> name;
  final Value<String> accessCode;
  final Value<String?> studentId;
  final Value<String?> email;
  final Value<int> rowid;
  const StudentsCompanion({
    this.classId = const Value.absent(),
    this.number = const Value.absent(),
    this.name = const Value.absent(),
    this.accessCode = const Value.absent(),
    this.studentId = const Value.absent(),
    this.email = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StudentsCompanion.insert({
    required String classId,
    required int number,
    required String name,
    this.accessCode = const Value.absent(),
    this.studentId = const Value.absent(),
    this.email = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : classId = Value(classId),
       number = Value(number),
       name = Value(name);
  static Insertable<StudentRow> custom({
    Expression<String>? classId,
    Expression<int>? number,
    Expression<String>? name,
    Expression<String>? accessCode,
    Expression<String>? studentId,
    Expression<String>? email,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (classId != null) 'class_id': classId,
      if (number != null) 'number': number,
      if (name != null) 'name': name,
      if (accessCode != null) 'access_code': accessCode,
      if (studentId != null) 'student_id': studentId,
      if (email != null) 'email': email,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StudentsCompanion copyWith({
    Value<String>? classId,
    Value<int>? number,
    Value<String>? name,
    Value<String>? accessCode,
    Value<String?>? studentId,
    Value<String?>? email,
    Value<int>? rowid,
  }) {
    return StudentsCompanion(
      classId: classId ?? this.classId,
      number: number ?? this.number,
      name: name ?? this.name,
      accessCode: accessCode ?? this.accessCode,
      studentId: studentId ?? this.studentId,
      email: email ?? this.email,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (accessCode.present) {
      map['access_code'] = Variable<String>(accessCode.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<String>(studentId.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudentsCompanion(')
          ..write('classId: $classId, ')
          ..write('number: $number, ')
          ..write('name: $name, ')
          ..write('accessCode: $accessCode, ')
          ..write('studentId: $studentId, ')
          ..write('email: $email, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExamsTable extends Exams with TableInfo<$ExamsTable, ExamRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _classIdMeta = const VerificationMeta(
    'classId',
  );
  @override
  late final GeneratedColumn<String> classId = GeneratedColumn<String>(
    'class_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES school_classes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionCountMeta = const VerificationMeta(
    'questionCount',
  );
  @override
  late final GeneratedColumn<int> questionCount = GeneratedColumn<int>(
    'question_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _choiceCountMeta = const VerificationMeta(
    'choiceCount',
  );
  @override
  late final GeneratedColumn<int> choiceCount = GeneratedColumn<int>(
    'choice_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int?>, String> answerKey =
      GeneratedColumn<String>(
        'answer_key',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<int?>>($ExamsTable.$converteranswerKey);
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
  static const VerificationMeta _gradingPeriodMeta = const VerificationMeta(
    'gradingPeriod',
  );
  @override
  late final GeneratedColumn<int> gradingPeriod = GeneratedColumn<int>(
    'grading_period',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gradeCategoryMeta = const VerificationMeta(
    'gradeCategory',
  );
  @override
  late final GeneratedColumn<String> gradeCategory = GeneratedColumn<String>(
    'grade_category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    classId,
    title,
    questionCount,
    choiceCount,
    answerKey,
    createdAt,
    gradingPeriod,
    gradeCategory,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exams';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    } else if (isInserting) {
      context.missing(_classIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('question_count')) {
      context.handle(
        _questionCountMeta,
        questionCount.isAcceptableOrUnknown(
          data['question_count']!,
          _questionCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionCountMeta);
    }
    if (data.containsKey('choice_count')) {
      context.handle(
        _choiceCountMeta,
        choiceCount.isAcceptableOrUnknown(
          data['choice_count']!,
          _choiceCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_choiceCountMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('grading_period')) {
      context.handle(
        _gradingPeriodMeta,
        gradingPeriod.isAcceptableOrUnknown(
          data['grading_period']!,
          _gradingPeriodMeta,
        ),
      );
    }
    if (data.containsKey('grade_category')) {
      context.handle(
        _gradeCategoryMeta,
        gradeCategory.isAcceptableOrUnknown(
          data['grade_category']!,
          _gradeCategoryMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExamRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      questionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_count'],
      )!,
      choiceCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}choice_count'],
      )!,
      answerKey: $ExamsTable.$converteranswerKey.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}answer_key'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      gradingPeriod: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grading_period'],
      ),
      gradeCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade_category'],
      ),
    );
  }

  @override
  $ExamsTable createAlias(String alias) {
    return $ExamsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<int?>, String> $converteranswerKey =
      const ChoiceListConverter();
}

class ExamRow extends DataClass implements Insertable<ExamRow> {
  final String id;
  final String classId;
  final String title;
  final int questionCount;
  final int choiceCount;
  final List<int?> answerKey;
  final DateTime createdAt;

  /// Grading period this test counts toward; null = not counted.
  final int? gradingPeriod;

  /// Id of the grading-scheme category this test counts under (Written
  /// Work, Term Exam, Quizzes…); null = not counted.
  final String? gradeCategory;
  const ExamRow({
    required this.id,
    required this.classId,
    required this.title,
    required this.questionCount,
    required this.choiceCount,
    required this.answerKey,
    required this.createdAt,
    this.gradingPeriod,
    this.gradeCategory,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['class_id'] = Variable<String>(classId);
    map['title'] = Variable<String>(title);
    map['question_count'] = Variable<int>(questionCount);
    map['choice_count'] = Variable<int>(choiceCount);
    {
      map['answer_key'] = Variable<String>(
        $ExamsTable.$converteranswerKey.toSql(answerKey),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || gradingPeriod != null) {
      map['grading_period'] = Variable<int>(gradingPeriod);
    }
    if (!nullToAbsent || gradeCategory != null) {
      map['grade_category'] = Variable<String>(gradeCategory);
    }
    return map;
  }

  ExamsCompanion toCompanion(bool nullToAbsent) {
    return ExamsCompanion(
      id: Value(id),
      classId: Value(classId),
      title: Value(title),
      questionCount: Value(questionCount),
      choiceCount: Value(choiceCount),
      answerKey: Value(answerKey),
      createdAt: Value(createdAt),
      gradingPeriod: gradingPeriod == null && nullToAbsent
          ? const Value.absent()
          : Value(gradingPeriod),
      gradeCategory: gradeCategory == null && nullToAbsent
          ? const Value.absent()
          : Value(gradeCategory),
    );
  }

  factory ExamRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamRow(
      id: serializer.fromJson<String>(json['id']),
      classId: serializer.fromJson<String>(json['classId']),
      title: serializer.fromJson<String>(json['title']),
      questionCount: serializer.fromJson<int>(json['questionCount']),
      choiceCount: serializer.fromJson<int>(json['choiceCount']),
      answerKey: serializer.fromJson<List<int?>>(json['answerKey']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      gradingPeriod: serializer.fromJson<int?>(json['gradingPeriod']),
      gradeCategory: serializer.fromJson<String?>(json['gradeCategory']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'classId': serializer.toJson<String>(classId),
      'title': serializer.toJson<String>(title),
      'questionCount': serializer.toJson<int>(questionCount),
      'choiceCount': serializer.toJson<int>(choiceCount),
      'answerKey': serializer.toJson<List<int?>>(answerKey),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'gradingPeriod': serializer.toJson<int?>(gradingPeriod),
      'gradeCategory': serializer.toJson<String?>(gradeCategory),
    };
  }

  ExamRow copyWith({
    String? id,
    String? classId,
    String? title,
    int? questionCount,
    int? choiceCount,
    List<int?>? answerKey,
    DateTime? createdAt,
    Value<int?> gradingPeriod = const Value.absent(),
    Value<String?> gradeCategory = const Value.absent(),
  }) => ExamRow(
    id: id ?? this.id,
    classId: classId ?? this.classId,
    title: title ?? this.title,
    questionCount: questionCount ?? this.questionCount,
    choiceCount: choiceCount ?? this.choiceCount,
    answerKey: answerKey ?? this.answerKey,
    createdAt: createdAt ?? this.createdAt,
    gradingPeriod: gradingPeriod.present
        ? gradingPeriod.value
        : this.gradingPeriod,
    gradeCategory: gradeCategory.present
        ? gradeCategory.value
        : this.gradeCategory,
  );
  ExamRow copyWithCompanion(ExamsCompanion data) {
    return ExamRow(
      id: data.id.present ? data.id.value : this.id,
      classId: data.classId.present ? data.classId.value : this.classId,
      title: data.title.present ? data.title.value : this.title,
      questionCount: data.questionCount.present
          ? data.questionCount.value
          : this.questionCount,
      choiceCount: data.choiceCount.present
          ? data.choiceCount.value
          : this.choiceCount,
      answerKey: data.answerKey.present ? data.answerKey.value : this.answerKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      gradingPeriod: data.gradingPeriod.present
          ? data.gradingPeriod.value
          : this.gradingPeriod,
      gradeCategory: data.gradeCategory.present
          ? data.gradeCategory.value
          : this.gradeCategory,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamRow(')
          ..write('id: $id, ')
          ..write('classId: $classId, ')
          ..write('title: $title, ')
          ..write('questionCount: $questionCount, ')
          ..write('choiceCount: $choiceCount, ')
          ..write('answerKey: $answerKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('gradingPeriod: $gradingPeriod, ')
          ..write('gradeCategory: $gradeCategory')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    classId,
    title,
    questionCount,
    choiceCount,
    answerKey,
    createdAt,
    gradingPeriod,
    gradeCategory,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamRow &&
          other.id == this.id &&
          other.classId == this.classId &&
          other.title == this.title &&
          other.questionCount == this.questionCount &&
          other.choiceCount == this.choiceCount &&
          other.answerKey == this.answerKey &&
          other.createdAt == this.createdAt &&
          other.gradingPeriod == this.gradingPeriod &&
          other.gradeCategory == this.gradeCategory);
}

class ExamsCompanion extends UpdateCompanion<ExamRow> {
  final Value<String> id;
  final Value<String> classId;
  final Value<String> title;
  final Value<int> questionCount;
  final Value<int> choiceCount;
  final Value<List<int?>> answerKey;
  final Value<DateTime> createdAt;
  final Value<int?> gradingPeriod;
  final Value<String?> gradeCategory;
  final Value<int> rowid;
  const ExamsCompanion({
    this.id = const Value.absent(),
    this.classId = const Value.absent(),
    this.title = const Value.absent(),
    this.questionCount = const Value.absent(),
    this.choiceCount = const Value.absent(),
    this.answerKey = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.gradingPeriod = const Value.absent(),
    this.gradeCategory = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExamsCompanion.insert({
    required String id,
    required String classId,
    required String title,
    required int questionCount,
    required int choiceCount,
    required List<int?> answerKey,
    required DateTime createdAt,
    this.gradingPeriod = const Value.absent(),
    this.gradeCategory = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       classId = Value(classId),
       title = Value(title),
       questionCount = Value(questionCount),
       choiceCount = Value(choiceCount),
       answerKey = Value(answerKey),
       createdAt = Value(createdAt);
  static Insertable<ExamRow> custom({
    Expression<String>? id,
    Expression<String>? classId,
    Expression<String>? title,
    Expression<int>? questionCount,
    Expression<int>? choiceCount,
    Expression<String>? answerKey,
    Expression<DateTime>? createdAt,
    Expression<int>? gradingPeriod,
    Expression<String>? gradeCategory,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (classId != null) 'class_id': classId,
      if (title != null) 'title': title,
      if (questionCount != null) 'question_count': questionCount,
      if (choiceCount != null) 'choice_count': choiceCount,
      if (answerKey != null) 'answer_key': answerKey,
      if (createdAt != null) 'created_at': createdAt,
      if (gradingPeriod != null) 'grading_period': gradingPeriod,
      if (gradeCategory != null) 'grade_category': gradeCategory,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExamsCompanion copyWith({
    Value<String>? id,
    Value<String>? classId,
    Value<String>? title,
    Value<int>? questionCount,
    Value<int>? choiceCount,
    Value<List<int?>>? answerKey,
    Value<DateTime>? createdAt,
    Value<int?>? gradingPeriod,
    Value<String?>? gradeCategory,
    Value<int>? rowid,
  }) {
    return ExamsCompanion(
      id: id ?? this.id,
      classId: classId ?? this.classId,
      title: title ?? this.title,
      questionCount: questionCount ?? this.questionCount,
      choiceCount: choiceCount ?? this.choiceCount,
      answerKey: answerKey ?? this.answerKey,
      createdAt: createdAt ?? this.createdAt,
      gradingPeriod: gradingPeriod ?? this.gradingPeriod,
      gradeCategory: gradeCategory ?? this.gradeCategory,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (questionCount.present) {
      map['question_count'] = Variable<int>(questionCount.value);
    }
    if (choiceCount.present) {
      map['choice_count'] = Variable<int>(choiceCount.value);
    }
    if (answerKey.present) {
      map['answer_key'] = Variable<String>(
        $ExamsTable.$converteranswerKey.toSql(answerKey.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (gradingPeriod.present) {
      map['grading_period'] = Variable<int>(gradingPeriod.value);
    }
    if (gradeCategory.present) {
      map['grade_category'] = Variable<String>(gradeCategory.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamsCompanion(')
          ..write('id: $id, ')
          ..write('classId: $classId, ')
          ..write('title: $title, ')
          ..write('questionCount: $questionCount, ')
          ..write('choiceCount: $choiceCount, ')
          ..write('answerKey: $answerKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('gradingPeriod: $gradingPeriod, ')
          ..write('gradeCategory: $gradeCategory, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExamResultsTable extends ExamResults
    with TableInfo<$ExamResultsTable, ResultRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamResultsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _examIdMeta = const VerificationMeta('examId');
  @override
  late final GeneratedColumn<String> examId = GeneratedColumn<String>(
    'exam_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exams (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _studentNumberMeta = const VerificationMeta(
    'studentNumber',
  );
  @override
  late final GeneratedColumn<int> studentNumber = GeneratedColumn<int>(
    'student_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int?>, String> answers =
      GeneratedColumn<String>(
        'answers',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<int?>>($ExamResultsTable.$converteranswers);
  static const VerificationMeta _scannedAtMeta = const VerificationMeta(
    'scannedAt',
  );
  @override
  late final GeneratedColumn<DateTime> scannedAt = GeneratedColumn<DateTime>(
    'scanned_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    examId,
    studentNumber,
    answers,
    scannedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_results';
  @override
  VerificationContext validateIntegrity(
    Insertable<ResultRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exam_id')) {
      context.handle(
        _examIdMeta,
        examId.isAcceptableOrUnknown(data['exam_id']!, _examIdMeta),
      );
    } else if (isInserting) {
      context.missing(_examIdMeta);
    }
    if (data.containsKey('student_number')) {
      context.handle(
        _studentNumberMeta,
        studentNumber.isAcceptableOrUnknown(
          data['student_number']!,
          _studentNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_studentNumberMeta);
    }
    if (data.containsKey('scanned_at')) {
      context.handle(
        _scannedAtMeta,
        scannedAt.isAcceptableOrUnknown(data['scanned_at']!, _scannedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_scannedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {examId, studentNumber};
  @override
  ResultRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ResultRow(
      examId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_id'],
      )!,
      studentNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_number'],
      )!,
      answers: $ExamResultsTable.$converteranswers.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}answers'],
        )!,
      ),
      scannedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scanned_at'],
      )!,
    );
  }

  @override
  $ExamResultsTable createAlias(String alias) {
    return $ExamResultsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<int?>, String> $converteranswers =
      const ChoiceListConverter();
}

class ResultRow extends DataClass implements Insertable<ResultRow> {
  final String examId;
  final int studentNumber;
  final List<int?> answers;
  final DateTime scannedAt;
  const ResultRow({
    required this.examId,
    required this.studentNumber,
    required this.answers,
    required this.scannedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exam_id'] = Variable<String>(examId);
    map['student_number'] = Variable<int>(studentNumber);
    {
      map['answers'] = Variable<String>(
        $ExamResultsTable.$converteranswers.toSql(answers),
      );
    }
    map['scanned_at'] = Variable<DateTime>(scannedAt);
    return map;
  }

  ExamResultsCompanion toCompanion(bool nullToAbsent) {
    return ExamResultsCompanion(
      examId: Value(examId),
      studentNumber: Value(studentNumber),
      answers: Value(answers),
      scannedAt: Value(scannedAt),
    );
  }

  factory ResultRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ResultRow(
      examId: serializer.fromJson<String>(json['examId']),
      studentNumber: serializer.fromJson<int>(json['studentNumber']),
      answers: serializer.fromJson<List<int?>>(json['answers']),
      scannedAt: serializer.fromJson<DateTime>(json['scannedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'examId': serializer.toJson<String>(examId),
      'studentNumber': serializer.toJson<int>(studentNumber),
      'answers': serializer.toJson<List<int?>>(answers),
      'scannedAt': serializer.toJson<DateTime>(scannedAt),
    };
  }

  ResultRow copyWith({
    String? examId,
    int? studentNumber,
    List<int?>? answers,
    DateTime? scannedAt,
  }) => ResultRow(
    examId: examId ?? this.examId,
    studentNumber: studentNumber ?? this.studentNumber,
    answers: answers ?? this.answers,
    scannedAt: scannedAt ?? this.scannedAt,
  );
  ResultRow copyWithCompanion(ExamResultsCompanion data) {
    return ResultRow(
      examId: data.examId.present ? data.examId.value : this.examId,
      studentNumber: data.studentNumber.present
          ? data.studentNumber.value
          : this.studentNumber,
      answers: data.answers.present ? data.answers.value : this.answers,
      scannedAt: data.scannedAt.present ? data.scannedAt.value : this.scannedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ResultRow(')
          ..write('examId: $examId, ')
          ..write('studentNumber: $studentNumber, ')
          ..write('answers: $answers, ')
          ..write('scannedAt: $scannedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(examId, studentNumber, answers, scannedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ResultRow &&
          other.examId == this.examId &&
          other.studentNumber == this.studentNumber &&
          other.answers == this.answers &&
          other.scannedAt == this.scannedAt);
}

class ExamResultsCompanion extends UpdateCompanion<ResultRow> {
  final Value<String> examId;
  final Value<int> studentNumber;
  final Value<List<int?>> answers;
  final Value<DateTime> scannedAt;
  final Value<int> rowid;
  const ExamResultsCompanion({
    this.examId = const Value.absent(),
    this.studentNumber = const Value.absent(),
    this.answers = const Value.absent(),
    this.scannedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExamResultsCompanion.insert({
    required String examId,
    required int studentNumber,
    required List<int?> answers,
    required DateTime scannedAt,
    this.rowid = const Value.absent(),
  }) : examId = Value(examId),
       studentNumber = Value(studentNumber),
       answers = Value(answers),
       scannedAt = Value(scannedAt);
  static Insertable<ResultRow> custom({
    Expression<String>? examId,
    Expression<int>? studentNumber,
    Expression<String>? answers,
    Expression<DateTime>? scannedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (examId != null) 'exam_id': examId,
      if (studentNumber != null) 'student_number': studentNumber,
      if (answers != null) 'answers': answers,
      if (scannedAt != null) 'scanned_at': scannedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExamResultsCompanion copyWith({
    Value<String>? examId,
    Value<int>? studentNumber,
    Value<List<int?>>? answers,
    Value<DateTime>? scannedAt,
    Value<int>? rowid,
  }) {
    return ExamResultsCompanion(
      examId: examId ?? this.examId,
      studentNumber: studentNumber ?? this.studentNumber,
      answers: answers ?? this.answers,
      scannedAt: scannedAt ?? this.scannedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (examId.present) {
      map['exam_id'] = Variable<String>(examId.value);
    }
    if (studentNumber.present) {
      map['student_number'] = Variable<int>(studentNumber.value);
    }
    if (answers.present) {
      map['answers'] = Variable<String>(
        $ExamResultsTable.$converteranswers.toSql(answers.value),
      );
    }
    if (scannedAt.present) {
      map['scanned_at'] = Variable<DateTime>(scannedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamResultsCompanion(')
          ..write('examId: $examId, ')
          ..write('studentNumber: $studentNumber, ')
          ..write('answers: $answers, ')
          ..write('scannedAt: $scannedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecordNamesTable extends RecordNames
    with TableInfo<$RecordNamesTable, RecordNameRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordNamesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _classIdMeta = const VerificationMeta(
    'classId',
  );
  @override
  late final GeneratedColumn<String> classId = GeneratedColumn<String>(
    'class_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES school_classes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _studentNumberMeta = const VerificationMeta(
    'studentNumber',
  );
  @override
  late final GeneratedColumn<int> studentNumber = GeneratedColumn<int>(
    'student_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studentNameMeta = const VerificationMeta(
    'studentName',
  );
  @override
  late final GeneratedColumn<String> studentName = GeneratedColumn<String>(
    'student_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordNameMeta = const VerificationMeta(
    'recordName',
  );
  @override
  late final GeneratedColumn<String> recordName = GeneratedColumn<String>(
    'record_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    classId,
    studentNumber,
    studentName,
    recordName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'record_names';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecordNameRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    } else if (isInserting) {
      context.missing(_classIdMeta);
    }
    if (data.containsKey('student_number')) {
      context.handle(
        _studentNumberMeta,
        studentNumber.isAcceptableOrUnknown(
          data['student_number']!,
          _studentNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_studentNumberMeta);
    }
    if (data.containsKey('student_name')) {
      context.handle(
        _studentNameMeta,
        studentName.isAcceptableOrUnknown(
          data['student_name']!,
          _studentNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_studentNameMeta);
    }
    if (data.containsKey('record_name')) {
      context.handle(
        _recordNameMeta,
        recordName.isAcceptableOrUnknown(data['record_name']!, _recordNameMeta),
      );
    } else if (isInserting) {
      context.missing(_recordNameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {classId, studentNumber};
  @override
  RecordNameRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecordNameRow(
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      )!,
      studentNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_number'],
      )!,
      studentName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}student_name'],
      )!,
      recordName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_name'],
      )!,
    );
  }

  @override
  $RecordNamesTable createAlias(String alias) {
    return $RecordNamesTable(attachedDatabase, alias);
  }
}

class RecordNameRow extends DataClass implements Insertable<RecordNameRow> {
  final String classId;
  final int studentNumber;

  /// The student's name when paired. A pairing is only reused while the
  /// student still has this name, so a new student given a freed-up number
  /// never inherits someone else's class-record row.
  final String studentName;
  final String recordName;
  const RecordNameRow({
    required this.classId,
    required this.studentNumber,
    required this.studentName,
    required this.recordName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['class_id'] = Variable<String>(classId);
    map['student_number'] = Variable<int>(studentNumber);
    map['student_name'] = Variable<String>(studentName);
    map['record_name'] = Variable<String>(recordName);
    return map;
  }

  RecordNamesCompanion toCompanion(bool nullToAbsent) {
    return RecordNamesCompanion(
      classId: Value(classId),
      studentNumber: Value(studentNumber),
      studentName: Value(studentName),
      recordName: Value(recordName),
    );
  }

  factory RecordNameRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecordNameRow(
      classId: serializer.fromJson<String>(json['classId']),
      studentNumber: serializer.fromJson<int>(json['studentNumber']),
      studentName: serializer.fromJson<String>(json['studentName']),
      recordName: serializer.fromJson<String>(json['recordName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'classId': serializer.toJson<String>(classId),
      'studentNumber': serializer.toJson<int>(studentNumber),
      'studentName': serializer.toJson<String>(studentName),
      'recordName': serializer.toJson<String>(recordName),
    };
  }

  RecordNameRow copyWith({
    String? classId,
    int? studentNumber,
    String? studentName,
    String? recordName,
  }) => RecordNameRow(
    classId: classId ?? this.classId,
    studentNumber: studentNumber ?? this.studentNumber,
    studentName: studentName ?? this.studentName,
    recordName: recordName ?? this.recordName,
  );
  RecordNameRow copyWithCompanion(RecordNamesCompanion data) {
    return RecordNameRow(
      classId: data.classId.present ? data.classId.value : this.classId,
      studentNumber: data.studentNumber.present
          ? data.studentNumber.value
          : this.studentNumber,
      studentName: data.studentName.present
          ? data.studentName.value
          : this.studentName,
      recordName: data.recordName.present
          ? data.recordName.value
          : this.recordName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecordNameRow(')
          ..write('classId: $classId, ')
          ..write('studentNumber: $studentNumber, ')
          ..write('studentName: $studentName, ')
          ..write('recordName: $recordName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(classId, studentNumber, studentName, recordName);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecordNameRow &&
          other.classId == this.classId &&
          other.studentNumber == this.studentNumber &&
          other.studentName == this.studentName &&
          other.recordName == this.recordName);
}

class RecordNamesCompanion extends UpdateCompanion<RecordNameRow> {
  final Value<String> classId;
  final Value<int> studentNumber;
  final Value<String> studentName;
  final Value<String> recordName;
  final Value<int> rowid;
  const RecordNamesCompanion({
    this.classId = const Value.absent(),
    this.studentNumber = const Value.absent(),
    this.studentName = const Value.absent(),
    this.recordName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecordNamesCompanion.insert({
    required String classId,
    required int studentNumber,
    required String studentName,
    required String recordName,
    this.rowid = const Value.absent(),
  }) : classId = Value(classId),
       studentNumber = Value(studentNumber),
       studentName = Value(studentName),
       recordName = Value(recordName);
  static Insertable<RecordNameRow> custom({
    Expression<String>? classId,
    Expression<int>? studentNumber,
    Expression<String>? studentName,
    Expression<String>? recordName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (classId != null) 'class_id': classId,
      if (studentNumber != null) 'student_number': studentNumber,
      if (studentName != null) 'student_name': studentName,
      if (recordName != null) 'record_name': recordName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecordNamesCompanion copyWith({
    Value<String>? classId,
    Value<int>? studentNumber,
    Value<String>? studentName,
    Value<String>? recordName,
    Value<int>? rowid,
  }) {
    return RecordNamesCompanion(
      classId: classId ?? this.classId,
      studentNumber: studentNumber ?? this.studentNumber,
      studentName: studentName ?? this.studentName,
      recordName: recordName ?? this.recordName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (studentNumber.present) {
      map['student_number'] = Variable<int>(studentNumber.value);
    }
    if (studentName.present) {
      map['student_name'] = Variable<String>(studentName.value);
    }
    if (recordName.present) {
      map['record_name'] = Variable<String>(recordName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordNamesCompanion(')
          ..write('classId: $classId, ')
          ..write('studentNumber: $studentNumber, ')
          ..write('studentName: $studentName, ')
          ..write('recordName: $recordName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecordPlacementsTable extends RecordPlacements
    with TableInfo<$RecordPlacementsTable, RecordPlacementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordPlacementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _examIdMeta = const VerificationMeta('examId');
  @override
  late final GeneratedColumn<String> examId = GeneratedColumn<String>(
    'exam_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exams (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sheetNameMeta = const VerificationMeta(
    'sheetName',
  );
  @override
  late final GeneratedColumn<String> sheetName = GeneratedColumn<String>(
    'sheet_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _columnIndexMeta = const VerificationMeta(
    'columnIndex',
  );
  @override
  late final GeneratedColumn<int> columnIndex = GeneratedColumn<int>(
    'column_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _highestScoreMeta = const VerificationMeta(
    'highestScore',
  );
  @override
  late final GeneratedColumn<int> highestScore = GeneratedColumn<int>(
    'highest_score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    examId,
    sheetName,
    columnIndex,
    highestScore,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'record_placements';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecordPlacementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exam_id')) {
      context.handle(
        _examIdMeta,
        examId.isAcceptableOrUnknown(data['exam_id']!, _examIdMeta),
      );
    } else if (isInserting) {
      context.missing(_examIdMeta);
    }
    if (data.containsKey('sheet_name')) {
      context.handle(
        _sheetNameMeta,
        sheetName.isAcceptableOrUnknown(data['sheet_name']!, _sheetNameMeta),
      );
    } else if (isInserting) {
      context.missing(_sheetNameMeta);
    }
    if (data.containsKey('column_index')) {
      context.handle(
        _columnIndexMeta,
        columnIndex.isAcceptableOrUnknown(
          data['column_index']!,
          _columnIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_columnIndexMeta);
    }
    if (data.containsKey('highest_score')) {
      context.handle(
        _highestScoreMeta,
        highestScore.isAcceptableOrUnknown(
          data['highest_score']!,
          _highestScoreMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_highestScoreMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {examId};
  @override
  RecordPlacementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecordPlacementRow(
      examId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_id'],
      )!,
      sheetName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sheet_name'],
      )!,
      columnIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}column_index'],
      )!,
      highestScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}highest_score'],
      )!,
    );
  }

  @override
  $RecordPlacementsTable createAlias(String alias) {
    return $RecordPlacementsTable(attachedDatabase, alias);
  }
}

class RecordPlacementRow extends DataClass
    implements Insertable<RecordPlacementRow> {
  final String examId;
  final String sheetName;
  final int columnIndex;

  /// The Highest Possible Score written there, to recognise the column.
  final int highestScore;
  const RecordPlacementRow({
    required this.examId,
    required this.sheetName,
    required this.columnIndex,
    required this.highestScore,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exam_id'] = Variable<String>(examId);
    map['sheet_name'] = Variable<String>(sheetName);
    map['column_index'] = Variable<int>(columnIndex);
    map['highest_score'] = Variable<int>(highestScore);
    return map;
  }

  RecordPlacementsCompanion toCompanion(bool nullToAbsent) {
    return RecordPlacementsCompanion(
      examId: Value(examId),
      sheetName: Value(sheetName),
      columnIndex: Value(columnIndex),
      highestScore: Value(highestScore),
    );
  }

  factory RecordPlacementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecordPlacementRow(
      examId: serializer.fromJson<String>(json['examId']),
      sheetName: serializer.fromJson<String>(json['sheetName']),
      columnIndex: serializer.fromJson<int>(json['columnIndex']),
      highestScore: serializer.fromJson<int>(json['highestScore']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'examId': serializer.toJson<String>(examId),
      'sheetName': serializer.toJson<String>(sheetName),
      'columnIndex': serializer.toJson<int>(columnIndex),
      'highestScore': serializer.toJson<int>(highestScore),
    };
  }

  RecordPlacementRow copyWith({
    String? examId,
    String? sheetName,
    int? columnIndex,
    int? highestScore,
  }) => RecordPlacementRow(
    examId: examId ?? this.examId,
    sheetName: sheetName ?? this.sheetName,
    columnIndex: columnIndex ?? this.columnIndex,
    highestScore: highestScore ?? this.highestScore,
  );
  RecordPlacementRow copyWithCompanion(RecordPlacementsCompanion data) {
    return RecordPlacementRow(
      examId: data.examId.present ? data.examId.value : this.examId,
      sheetName: data.sheetName.present ? data.sheetName.value : this.sheetName,
      columnIndex: data.columnIndex.present
          ? data.columnIndex.value
          : this.columnIndex,
      highestScore: data.highestScore.present
          ? data.highestScore.value
          : this.highestScore,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecordPlacementRow(')
          ..write('examId: $examId, ')
          ..write('sheetName: $sheetName, ')
          ..write('columnIndex: $columnIndex, ')
          ..write('highestScore: $highestScore')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(examId, sheetName, columnIndex, highestScore);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecordPlacementRow &&
          other.examId == this.examId &&
          other.sheetName == this.sheetName &&
          other.columnIndex == this.columnIndex &&
          other.highestScore == this.highestScore);
}

class RecordPlacementsCompanion extends UpdateCompanion<RecordPlacementRow> {
  final Value<String> examId;
  final Value<String> sheetName;
  final Value<int> columnIndex;
  final Value<int> highestScore;
  final Value<int> rowid;
  const RecordPlacementsCompanion({
    this.examId = const Value.absent(),
    this.sheetName = const Value.absent(),
    this.columnIndex = const Value.absent(),
    this.highestScore = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecordPlacementsCompanion.insert({
    required String examId,
    required String sheetName,
    required int columnIndex,
    required int highestScore,
    this.rowid = const Value.absent(),
  }) : examId = Value(examId),
       sheetName = Value(sheetName),
       columnIndex = Value(columnIndex),
       highestScore = Value(highestScore);
  static Insertable<RecordPlacementRow> custom({
    Expression<String>? examId,
    Expression<String>? sheetName,
    Expression<int>? columnIndex,
    Expression<int>? highestScore,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (examId != null) 'exam_id': examId,
      if (sheetName != null) 'sheet_name': sheetName,
      if (columnIndex != null) 'column_index': columnIndex,
      if (highestScore != null) 'highest_score': highestScore,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecordPlacementsCompanion copyWith({
    Value<String>? examId,
    Value<String>? sheetName,
    Value<int>? columnIndex,
    Value<int>? highestScore,
    Value<int>? rowid,
  }) {
    return RecordPlacementsCompanion(
      examId: examId ?? this.examId,
      sheetName: sheetName ?? this.sheetName,
      columnIndex: columnIndex ?? this.columnIndex,
      highestScore: highestScore ?? this.highestScore,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (examId.present) {
      map['exam_id'] = Variable<String>(examId.value);
    }
    if (sheetName.present) {
      map['sheet_name'] = Variable<String>(sheetName.value);
    }
    if (columnIndex.present) {
      map['column_index'] = Variable<int>(columnIndex.value);
    }
    if (highestScore.present) {
      map['highest_score'] = Variable<int>(highestScore.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordPlacementsCompanion(')
          ..write('examId: $examId, ')
          ..write('sheetName: $sheetName, ')
          ..write('columnIndex: $columnIndex, ')
          ..write('highestScore: $highestScore, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GradedTasksTable extends GradedTasks
    with TableInfo<$GradedTasksTable, GradedTaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GradedTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _classIdMeta = const VerificationMeta(
    'classId',
  );
  @override
  late final GeneratedColumn<String> classId = GeneratedColumn<String>(
    'class_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES school_classes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _highestScoreMeta = const VerificationMeta(
    'highestScore',
  );
  @override
  late final GeneratedColumn<double> highestScore = GeneratedColumn<double>(
    'highest_score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gradingPeriodMeta = const VerificationMeta(
    'gradingPeriod',
  );
  @override
  late final GeneratedColumn<int> gradingPeriod = GeneratedColumn<int>(
    'grading_period',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gradeCategoryMeta = const VerificationMeta(
    'gradeCategory',
  );
  @override
  late final GeneratedColumn<String> gradeCategory = GeneratedColumn<String>(
    'grade_category',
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
  static const VerificationMeta _criteriaMeta = const VerificationMeta(
    'criteria',
  );
  @override
  late final GeneratedColumn<String> criteria = GeneratedColumn<String>(
    'criteria',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    classId,
    title,
    highestScore,
    gradingPeriod,
    gradeCategory,
    createdAt,
    criteria,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'graded_tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<GradedTaskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    } else if (isInserting) {
      context.missing(_classIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('highest_score')) {
      context.handle(
        _highestScoreMeta,
        highestScore.isAcceptableOrUnknown(
          data['highest_score']!,
          _highestScoreMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_highestScoreMeta);
    }
    if (data.containsKey('grading_period')) {
      context.handle(
        _gradingPeriodMeta,
        gradingPeriod.isAcceptableOrUnknown(
          data['grading_period']!,
          _gradingPeriodMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_gradingPeriodMeta);
    }
    if (data.containsKey('grade_category')) {
      context.handle(
        _gradeCategoryMeta,
        gradeCategory.isAcceptableOrUnknown(
          data['grade_category']!,
          _gradeCategoryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_gradeCategoryMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('criteria')) {
      context.handle(
        _criteriaMeta,
        criteria.isAcceptableOrUnknown(data['criteria']!, _criteriaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GradedTaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GradedTaskRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      highestScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}highest_score'],
      )!,
      gradingPeriod: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grading_period'],
      )!,
      gradeCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade_category'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      criteria: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}criteria'],
      ),
    );
  }

  @override
  $GradedTasksTable createAlias(String alias) {
    return $GradedTasksTable(attachedDatabase, alias);
  }
}

class GradedTaskRow extends DataClass implements Insertable<GradedTaskRow> {
  final String id;
  final String classId;
  final String title;

  /// The Highest Possible Score; may have decimals (a rubric out of 2.5).
  final double highestScore;
  final int gradingPeriod;

  /// Id of the grading-scheme leaf it counts under.
  final String gradeCategory;
  final DateTime createdAt;

  /// A rubric's criteria as a JSON list of labels; null for work scored
  /// directly.
  final String? criteria;
  const GradedTaskRow({
    required this.id,
    required this.classId,
    required this.title,
    required this.highestScore,
    required this.gradingPeriod,
    required this.gradeCategory,
    required this.createdAt,
    this.criteria,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['class_id'] = Variable<String>(classId);
    map['title'] = Variable<String>(title);
    map['highest_score'] = Variable<double>(highestScore);
    map['grading_period'] = Variable<int>(gradingPeriod);
    map['grade_category'] = Variable<String>(gradeCategory);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || criteria != null) {
      map['criteria'] = Variable<String>(criteria);
    }
    return map;
  }

  GradedTasksCompanion toCompanion(bool nullToAbsent) {
    return GradedTasksCompanion(
      id: Value(id),
      classId: Value(classId),
      title: Value(title),
      highestScore: Value(highestScore),
      gradingPeriod: Value(gradingPeriod),
      gradeCategory: Value(gradeCategory),
      createdAt: Value(createdAt),
      criteria: criteria == null && nullToAbsent
          ? const Value.absent()
          : Value(criteria),
    );
  }

  factory GradedTaskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GradedTaskRow(
      id: serializer.fromJson<String>(json['id']),
      classId: serializer.fromJson<String>(json['classId']),
      title: serializer.fromJson<String>(json['title']),
      highestScore: serializer.fromJson<double>(json['highestScore']),
      gradingPeriod: serializer.fromJson<int>(json['gradingPeriod']),
      gradeCategory: serializer.fromJson<String>(json['gradeCategory']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      criteria: serializer.fromJson<String?>(json['criteria']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'classId': serializer.toJson<String>(classId),
      'title': serializer.toJson<String>(title),
      'highestScore': serializer.toJson<double>(highestScore),
      'gradingPeriod': serializer.toJson<int>(gradingPeriod),
      'gradeCategory': serializer.toJson<String>(gradeCategory),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'criteria': serializer.toJson<String?>(criteria),
    };
  }

  GradedTaskRow copyWith({
    String? id,
    String? classId,
    String? title,
    double? highestScore,
    int? gradingPeriod,
    String? gradeCategory,
    DateTime? createdAt,
    Value<String?> criteria = const Value.absent(),
  }) => GradedTaskRow(
    id: id ?? this.id,
    classId: classId ?? this.classId,
    title: title ?? this.title,
    highestScore: highestScore ?? this.highestScore,
    gradingPeriod: gradingPeriod ?? this.gradingPeriod,
    gradeCategory: gradeCategory ?? this.gradeCategory,
    createdAt: createdAt ?? this.createdAt,
    criteria: criteria.present ? criteria.value : this.criteria,
  );
  GradedTaskRow copyWithCompanion(GradedTasksCompanion data) {
    return GradedTaskRow(
      id: data.id.present ? data.id.value : this.id,
      classId: data.classId.present ? data.classId.value : this.classId,
      title: data.title.present ? data.title.value : this.title,
      highestScore: data.highestScore.present
          ? data.highestScore.value
          : this.highestScore,
      gradingPeriod: data.gradingPeriod.present
          ? data.gradingPeriod.value
          : this.gradingPeriod,
      gradeCategory: data.gradeCategory.present
          ? data.gradeCategory.value
          : this.gradeCategory,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      criteria: data.criteria.present ? data.criteria.value : this.criteria,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GradedTaskRow(')
          ..write('id: $id, ')
          ..write('classId: $classId, ')
          ..write('title: $title, ')
          ..write('highestScore: $highestScore, ')
          ..write('gradingPeriod: $gradingPeriod, ')
          ..write('gradeCategory: $gradeCategory, ')
          ..write('createdAt: $createdAt, ')
          ..write('criteria: $criteria')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    classId,
    title,
    highestScore,
    gradingPeriod,
    gradeCategory,
    createdAt,
    criteria,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GradedTaskRow &&
          other.id == this.id &&
          other.classId == this.classId &&
          other.title == this.title &&
          other.highestScore == this.highestScore &&
          other.gradingPeriod == this.gradingPeriod &&
          other.gradeCategory == this.gradeCategory &&
          other.createdAt == this.createdAt &&
          other.criteria == this.criteria);
}

class GradedTasksCompanion extends UpdateCompanion<GradedTaskRow> {
  final Value<String> id;
  final Value<String> classId;
  final Value<String> title;
  final Value<double> highestScore;
  final Value<int> gradingPeriod;
  final Value<String> gradeCategory;
  final Value<DateTime> createdAt;
  final Value<String?> criteria;
  final Value<int> rowid;
  const GradedTasksCompanion({
    this.id = const Value.absent(),
    this.classId = const Value.absent(),
    this.title = const Value.absent(),
    this.highestScore = const Value.absent(),
    this.gradingPeriod = const Value.absent(),
    this.gradeCategory = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.criteria = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GradedTasksCompanion.insert({
    required String id,
    required String classId,
    required String title,
    required double highestScore,
    required int gradingPeriod,
    required String gradeCategory,
    required DateTime createdAt,
    this.criteria = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       classId = Value(classId),
       title = Value(title),
       highestScore = Value(highestScore),
       gradingPeriod = Value(gradingPeriod),
       gradeCategory = Value(gradeCategory),
       createdAt = Value(createdAt);
  static Insertable<GradedTaskRow> custom({
    Expression<String>? id,
    Expression<String>? classId,
    Expression<String>? title,
    Expression<double>? highestScore,
    Expression<int>? gradingPeriod,
    Expression<String>? gradeCategory,
    Expression<DateTime>? createdAt,
    Expression<String>? criteria,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (classId != null) 'class_id': classId,
      if (title != null) 'title': title,
      if (highestScore != null) 'highest_score': highestScore,
      if (gradingPeriod != null) 'grading_period': gradingPeriod,
      if (gradeCategory != null) 'grade_category': gradeCategory,
      if (createdAt != null) 'created_at': createdAt,
      if (criteria != null) 'criteria': criteria,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GradedTasksCompanion copyWith({
    Value<String>? id,
    Value<String>? classId,
    Value<String>? title,
    Value<double>? highestScore,
    Value<int>? gradingPeriod,
    Value<String>? gradeCategory,
    Value<DateTime>? createdAt,
    Value<String?>? criteria,
    Value<int>? rowid,
  }) {
    return GradedTasksCompanion(
      id: id ?? this.id,
      classId: classId ?? this.classId,
      title: title ?? this.title,
      highestScore: highestScore ?? this.highestScore,
      gradingPeriod: gradingPeriod ?? this.gradingPeriod,
      gradeCategory: gradeCategory ?? this.gradeCategory,
      createdAt: createdAt ?? this.createdAt,
      criteria: criteria ?? this.criteria,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (highestScore.present) {
      map['highest_score'] = Variable<double>(highestScore.value);
    }
    if (gradingPeriod.present) {
      map['grading_period'] = Variable<int>(gradingPeriod.value);
    }
    if (gradeCategory.present) {
      map['grade_category'] = Variable<String>(gradeCategory.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (criteria.present) {
      map['criteria'] = Variable<String>(criteria.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GradedTasksCompanion(')
          ..write('id: $id, ')
          ..write('classId: $classId, ')
          ..write('title: $title, ')
          ..write('highestScore: $highestScore, ')
          ..write('gradingPeriod: $gradingPeriod, ')
          ..write('gradeCategory: $gradeCategory, ')
          ..write('createdAt: $createdAt, ')
          ..write('criteria: $criteria, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TaskScoresTable extends TaskScores
    with TableInfo<$TaskScoresTable, TaskScoreRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaskScoresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES graded_tasks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _studentNumberMeta = const VerificationMeta(
    'studentNumber',
  );
  @override
  late final GeneratedColumn<int> studentNumber = GeneratedColumn<int>(
    'student_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [taskId, studentNumber, score];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'task_scores';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskScoreRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('student_number')) {
      context.handle(
        _studentNumberMeta,
        studentNumber.isAcceptableOrUnknown(
          data['student_number']!,
          _studentNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_studentNumberMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {taskId, studentNumber};
  @override
  TaskScoreRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskScoreRow(
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      studentNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_number'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      ),
    );
  }

  @override
  $TaskScoresTable createAlias(String alias) {
    return $TaskScoresTable(attachedDatabase, alias);
  }
}

class TaskScoreRow extends DataClass implements Insertable<TaskScoreRow> {
  final String taskId;
  final int studentNumber;
  final double? score;
  const TaskScoreRow({
    required this.taskId,
    required this.studentNumber,
    this.score,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['task_id'] = Variable<String>(taskId);
    map['student_number'] = Variable<int>(studentNumber);
    if (!nullToAbsent || score != null) {
      map['score'] = Variable<double>(score);
    }
    return map;
  }

  TaskScoresCompanion toCompanion(bool nullToAbsent) {
    return TaskScoresCompanion(
      taskId: Value(taskId),
      studentNumber: Value(studentNumber),
      score: score == null && nullToAbsent
          ? const Value.absent()
          : Value(score),
    );
  }

  factory TaskScoreRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskScoreRow(
      taskId: serializer.fromJson<String>(json['taskId']),
      studentNumber: serializer.fromJson<int>(json['studentNumber']),
      score: serializer.fromJson<double?>(json['score']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'taskId': serializer.toJson<String>(taskId),
      'studentNumber': serializer.toJson<int>(studentNumber),
      'score': serializer.toJson<double?>(score),
    };
  }

  TaskScoreRow copyWith({
    String? taskId,
    int? studentNumber,
    Value<double?> score = const Value.absent(),
  }) => TaskScoreRow(
    taskId: taskId ?? this.taskId,
    studentNumber: studentNumber ?? this.studentNumber,
    score: score.present ? score.value : this.score,
  );
  TaskScoreRow copyWithCompanion(TaskScoresCompanion data) {
    return TaskScoreRow(
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      studentNumber: data.studentNumber.present
          ? data.studentNumber.value
          : this.studentNumber,
      score: data.score.present ? data.score.value : this.score,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskScoreRow(')
          ..write('taskId: $taskId, ')
          ..write('studentNumber: $studentNumber, ')
          ..write('score: $score')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(taskId, studentNumber, score);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskScoreRow &&
          other.taskId == this.taskId &&
          other.studentNumber == this.studentNumber &&
          other.score == this.score);
}

class TaskScoresCompanion extends UpdateCompanion<TaskScoreRow> {
  final Value<String> taskId;
  final Value<int> studentNumber;
  final Value<double?> score;
  final Value<int> rowid;
  const TaskScoresCompanion({
    this.taskId = const Value.absent(),
    this.studentNumber = const Value.absent(),
    this.score = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaskScoresCompanion.insert({
    required String taskId,
    required int studentNumber,
    this.score = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : taskId = Value(taskId),
       studentNumber = Value(studentNumber);
  static Insertable<TaskScoreRow> custom({
    Expression<String>? taskId,
    Expression<int>? studentNumber,
    Expression<double>? score,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (taskId != null) 'task_id': taskId,
      if (studentNumber != null) 'student_number': studentNumber,
      if (score != null) 'score': score,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaskScoresCompanion copyWith({
    Value<String>? taskId,
    Value<int>? studentNumber,
    Value<double?>? score,
    Value<int>? rowid,
  }) {
    return TaskScoresCompanion(
      taskId: taskId ?? this.taskId,
      studentNumber: studentNumber ?? this.studentNumber,
      score: score ?? this.score,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (studentNumber.present) {
      map['student_number'] = Variable<int>(studentNumber.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaskScoresCompanion(')
          ..write('taskId: $taskId, ')
          ..write('studentNumber: $studentNumber, ')
          ..write('score: $score, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RubricRatingsTable extends RubricRatings
    with TableInfo<$RubricRatingsTable, RubricRatingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RubricRatingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES graded_tasks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _studentNumberMeta = const VerificationMeta(
    'studentNumber',
  );
  @override
  late final GeneratedColumn<int> studentNumber = GeneratedColumn<int>(
    'student_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _criterionMeta = const VerificationMeta(
    'criterion',
  );
  @override
  late final GeneratedColumn<int> criterion = GeneratedColumn<int>(
    'criterion',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<double> rating = GeneratedColumn<double>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    taskId,
    studentNumber,
    criterion,
    rating,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rubric_ratings';
  @override
  VerificationContext validateIntegrity(
    Insertable<RubricRatingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('student_number')) {
      context.handle(
        _studentNumberMeta,
        studentNumber.isAcceptableOrUnknown(
          data['student_number']!,
          _studentNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_studentNumberMeta);
    }
    if (data.containsKey('criterion')) {
      context.handle(
        _criterionMeta,
        criterion.isAcceptableOrUnknown(data['criterion']!, _criterionMeta),
      );
    } else if (isInserting) {
      context.missing(_criterionMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {taskId, studentNumber, criterion};
  @override
  RubricRatingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RubricRatingRow(
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      studentNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_number'],
      )!,
      criterion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}criterion'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rating'],
      )!,
    );
  }

  @override
  $RubricRatingsTable createAlias(String alias) {
    return $RubricRatingsTable(attachedDatabase, alias);
  }
}

class RubricRatingRow extends DataClass implements Insertable<RubricRatingRow> {
  final String taskId;
  final int studentNumber;

  /// Index into the task's criteria.
  final int criterion;
  final double rating;
  const RubricRatingRow({
    required this.taskId,
    required this.studentNumber,
    required this.criterion,
    required this.rating,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['task_id'] = Variable<String>(taskId);
    map['student_number'] = Variable<int>(studentNumber);
    map['criterion'] = Variable<int>(criterion);
    map['rating'] = Variable<double>(rating);
    return map;
  }

  RubricRatingsCompanion toCompanion(bool nullToAbsent) {
    return RubricRatingsCompanion(
      taskId: Value(taskId),
      studentNumber: Value(studentNumber),
      criterion: Value(criterion),
      rating: Value(rating),
    );
  }

  factory RubricRatingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RubricRatingRow(
      taskId: serializer.fromJson<String>(json['taskId']),
      studentNumber: serializer.fromJson<int>(json['studentNumber']),
      criterion: serializer.fromJson<int>(json['criterion']),
      rating: serializer.fromJson<double>(json['rating']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'taskId': serializer.toJson<String>(taskId),
      'studentNumber': serializer.toJson<int>(studentNumber),
      'criterion': serializer.toJson<int>(criterion),
      'rating': serializer.toJson<double>(rating),
    };
  }

  RubricRatingRow copyWith({
    String? taskId,
    int? studentNumber,
    int? criterion,
    double? rating,
  }) => RubricRatingRow(
    taskId: taskId ?? this.taskId,
    studentNumber: studentNumber ?? this.studentNumber,
    criterion: criterion ?? this.criterion,
    rating: rating ?? this.rating,
  );
  RubricRatingRow copyWithCompanion(RubricRatingsCompanion data) {
    return RubricRatingRow(
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      studentNumber: data.studentNumber.present
          ? data.studentNumber.value
          : this.studentNumber,
      criterion: data.criterion.present ? data.criterion.value : this.criterion,
      rating: data.rating.present ? data.rating.value : this.rating,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RubricRatingRow(')
          ..write('taskId: $taskId, ')
          ..write('studentNumber: $studentNumber, ')
          ..write('criterion: $criterion, ')
          ..write('rating: $rating')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(taskId, studentNumber, criterion, rating);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RubricRatingRow &&
          other.taskId == this.taskId &&
          other.studentNumber == this.studentNumber &&
          other.criterion == this.criterion &&
          other.rating == this.rating);
}

class RubricRatingsCompanion extends UpdateCompanion<RubricRatingRow> {
  final Value<String> taskId;
  final Value<int> studentNumber;
  final Value<int> criterion;
  final Value<double> rating;
  final Value<int> rowid;
  const RubricRatingsCompanion({
    this.taskId = const Value.absent(),
    this.studentNumber = const Value.absent(),
    this.criterion = const Value.absent(),
    this.rating = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RubricRatingsCompanion.insert({
    required String taskId,
    required int studentNumber,
    required int criterion,
    required double rating,
    this.rowid = const Value.absent(),
  }) : taskId = Value(taskId),
       studentNumber = Value(studentNumber),
       criterion = Value(criterion),
       rating = Value(rating);
  static Insertable<RubricRatingRow> custom({
    Expression<String>? taskId,
    Expression<int>? studentNumber,
    Expression<int>? criterion,
    Expression<double>? rating,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (taskId != null) 'task_id': taskId,
      if (studentNumber != null) 'student_number': studentNumber,
      if (criterion != null) 'criterion': criterion,
      if (rating != null) 'rating': rating,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RubricRatingsCompanion copyWith({
    Value<String>? taskId,
    Value<int>? studentNumber,
    Value<int>? criterion,
    Value<double>? rating,
    Value<int>? rowid,
  }) {
    return RubricRatingsCompanion(
      taskId: taskId ?? this.taskId,
      studentNumber: studentNumber ?? this.studentNumber,
      criterion: criterion ?? this.criterion,
      rating: rating ?? this.rating,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (studentNumber.present) {
      map['student_number'] = Variable<int>(studentNumber.value);
    }
    if (criterion.present) {
      map['criterion'] = Variable<int>(criterion.value);
    }
    if (rating.present) {
      map['rating'] = Variable<double>(rating.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RubricRatingsCompanion(')
          ..write('taskId: $taskId, ')
          ..write('studentNumber: $studentNumber, ')
          ..write('criterion: $criterion, ')
          ..write('rating: $rating, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttendanceSessionsTable extends AttendanceSessions
    with TableInfo<$AttendanceSessionsTable, AttendanceSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _classIdMeta = const VerificationMeta(
    'classId',
  );
  @override
  late final GeneratedColumn<String> classId = GeneratedColumn<String>(
    'class_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES school_classes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _gradingPeriodMeta = const VerificationMeta(
    'gradingPeriod',
  );
  @override
  late final GeneratedColumn<int> gradingPeriod = GeneratedColumn<int>(
    'grading_period',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    classId,
    gradingPeriod,
    date,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttendanceSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    } else if (isInserting) {
      context.missing(_classIdMeta);
    }
    if (data.containsKey('grading_period')) {
      context.handle(
        _gradingPeriodMeta,
        gradingPeriod.isAcceptableOrUnknown(
          data['grading_period']!,
          _gradingPeriodMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_gradingPeriodMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttendanceSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      )!,
      gradingPeriod: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grading_period'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AttendanceSessionsTable createAlias(String alias) {
    return $AttendanceSessionsTable(attachedDatabase, alias);
  }
}

class AttendanceSessionRow extends DataClass
    implements Insertable<AttendanceSessionRow> {
  final String id;
  final String classId;
  final int gradingPeriod;
  final DateTime date;
  final DateTime createdAt;
  const AttendanceSessionRow({
    required this.id,
    required this.classId,
    required this.gradingPeriod,
    required this.date,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['class_id'] = Variable<String>(classId);
    map['grading_period'] = Variable<int>(gradingPeriod);
    map['date'] = Variable<DateTime>(date);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AttendanceSessionsCompanion toCompanion(bool nullToAbsent) {
    return AttendanceSessionsCompanion(
      id: Value(id),
      classId: Value(classId),
      gradingPeriod: Value(gradingPeriod),
      date: Value(date),
      createdAt: Value(createdAt),
    );
  }

  factory AttendanceSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceSessionRow(
      id: serializer.fromJson<String>(json['id']),
      classId: serializer.fromJson<String>(json['classId']),
      gradingPeriod: serializer.fromJson<int>(json['gradingPeriod']),
      date: serializer.fromJson<DateTime>(json['date']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'classId': serializer.toJson<String>(classId),
      'gradingPeriod': serializer.toJson<int>(gradingPeriod),
      'date': serializer.toJson<DateTime>(date),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AttendanceSessionRow copyWith({
    String? id,
    String? classId,
    int? gradingPeriod,
    DateTime? date,
    DateTime? createdAt,
  }) => AttendanceSessionRow(
    id: id ?? this.id,
    classId: classId ?? this.classId,
    gradingPeriod: gradingPeriod ?? this.gradingPeriod,
    date: date ?? this.date,
    createdAt: createdAt ?? this.createdAt,
  );
  AttendanceSessionRow copyWithCompanion(AttendanceSessionsCompanion data) {
    return AttendanceSessionRow(
      id: data.id.present ? data.id.value : this.id,
      classId: data.classId.present ? data.classId.value : this.classId,
      gradingPeriod: data.gradingPeriod.present
          ? data.gradingPeriod.value
          : this.gradingPeriod,
      date: data.date.present ? data.date.value : this.date,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceSessionRow(')
          ..write('id: $id, ')
          ..write('classId: $classId, ')
          ..write('gradingPeriod: $gradingPeriod, ')
          ..write('date: $date, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, classId, gradingPeriod, date, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceSessionRow &&
          other.id == this.id &&
          other.classId == this.classId &&
          other.gradingPeriod == this.gradingPeriod &&
          other.date == this.date &&
          other.createdAt == this.createdAt);
}

class AttendanceSessionsCompanion
    extends UpdateCompanion<AttendanceSessionRow> {
  final Value<String> id;
  final Value<String> classId;
  final Value<int> gradingPeriod;
  final Value<DateTime> date;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AttendanceSessionsCompanion({
    this.id = const Value.absent(),
    this.classId = const Value.absent(),
    this.gradingPeriod = const Value.absent(),
    this.date = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttendanceSessionsCompanion.insert({
    required String id,
    required String classId,
    required int gradingPeriod,
    required DateTime date,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       classId = Value(classId),
       gradingPeriod = Value(gradingPeriod),
       date = Value(date),
       createdAt = Value(createdAt);
  static Insertable<AttendanceSessionRow> custom({
    Expression<String>? id,
    Expression<String>? classId,
    Expression<int>? gradingPeriod,
    Expression<DateTime>? date,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (classId != null) 'class_id': classId,
      if (gradingPeriod != null) 'grading_period': gradingPeriod,
      if (date != null) 'date': date,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttendanceSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? classId,
    Value<int>? gradingPeriod,
    Value<DateTime>? date,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AttendanceSessionsCompanion(
      id: id ?? this.id,
      classId: classId ?? this.classId,
      gradingPeriod: gradingPeriod ?? this.gradingPeriod,
      date: date ?? this.date,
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
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (gradingPeriod.present) {
      map['grading_period'] = Variable<int>(gradingPeriod.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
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
    return (StringBuffer('AttendanceSessionsCompanion(')
          ..write('id: $id, ')
          ..write('classId: $classId, ')
          ..write('gradingPeriod: $gradingPeriod, ')
          ..write('date: $date, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttendanceMarksTable extends AttendanceMarks
    with TableInfo<$AttendanceMarksTable, AttendanceMarkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceMarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES attendance_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _studentNumberMeta = const VerificationMeta(
    'studentNumber',
  );
  @override
  late final GeneratedColumn<int> studentNumber = GeneratedColumn<int>(
    'student_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  @override
  List<GeneratedColumn> get $columns => [sessionId, studentNumber, status];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance_marks';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttendanceMarkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('student_number')) {
      context.handle(
        _studentNumberMeta,
        studentNumber.isAcceptableOrUnknown(
          data['student_number']!,
          _studentNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_studentNumberMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId, studentNumber};
  @override
  AttendanceMarkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceMarkRow(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      studentNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_number'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $AttendanceMarksTable createAlias(String alias) {
    return $AttendanceMarksTable(attachedDatabase, alias);
  }
}

class AttendanceMarkRow extends DataClass
    implements Insertable<AttendanceMarkRow> {
  final String sessionId;
  final int studentNumber;
  final String status;
  const AttendanceMarkRow({
    required this.sessionId,
    required this.studentNumber,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['student_number'] = Variable<int>(studentNumber);
    map['status'] = Variable<String>(status);
    return map;
  }

  AttendanceMarksCompanion toCompanion(bool nullToAbsent) {
    return AttendanceMarksCompanion(
      sessionId: Value(sessionId),
      studentNumber: Value(studentNumber),
      status: Value(status),
    );
  }

  factory AttendanceMarkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceMarkRow(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      studentNumber: serializer.fromJson<int>(json['studentNumber']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'studentNumber': serializer.toJson<int>(studentNumber),
      'status': serializer.toJson<String>(status),
    };
  }

  AttendanceMarkRow copyWith({
    String? sessionId,
    int? studentNumber,
    String? status,
  }) => AttendanceMarkRow(
    sessionId: sessionId ?? this.sessionId,
    studentNumber: studentNumber ?? this.studentNumber,
    status: status ?? this.status,
  );
  AttendanceMarkRow copyWithCompanion(AttendanceMarksCompanion data) {
    return AttendanceMarkRow(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      studentNumber: data.studentNumber.present
          ? data.studentNumber.value
          : this.studentNumber,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceMarkRow(')
          ..write('sessionId: $sessionId, ')
          ..write('studentNumber: $studentNumber, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sessionId, studentNumber, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceMarkRow &&
          other.sessionId == this.sessionId &&
          other.studentNumber == this.studentNumber &&
          other.status == this.status);
}

class AttendanceMarksCompanion extends UpdateCompanion<AttendanceMarkRow> {
  final Value<String> sessionId;
  final Value<int> studentNumber;
  final Value<String> status;
  final Value<int> rowid;
  const AttendanceMarksCompanion({
    this.sessionId = const Value.absent(),
    this.studentNumber = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttendanceMarksCompanion.insert({
    required String sessionId,
    required int studentNumber,
    required String status,
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       studentNumber = Value(studentNumber),
       status = Value(status);
  static Insertable<AttendanceMarkRow> custom({
    Expression<String>? sessionId,
    Expression<int>? studentNumber,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (studentNumber != null) 'student_number': studentNumber,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttendanceMarksCompanion copyWith({
    Value<String>? sessionId,
    Value<int>? studentNumber,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return AttendanceMarksCompanion(
      sessionId: sessionId ?? this.sessionId,
      studentNumber: studentNumber ?? this.studentNumber,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (studentNumber.present) {
      map['student_number'] = Variable<int>(studentNumber.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceMarksCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('studentNumber: $studentNumber, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SchoolClassesTable schoolClasses = $SchoolClassesTable(this);
  late final $StudentsTable students = $StudentsTable(this);
  late final $ExamsTable exams = $ExamsTable(this);
  late final $ExamResultsTable examResults = $ExamResultsTable(this);
  late final $RecordNamesTable recordNames = $RecordNamesTable(this);
  late final $RecordPlacementsTable recordPlacements = $RecordPlacementsTable(
    this,
  );
  late final $SettingsTable settings = $SettingsTable(this);
  late final $GradedTasksTable gradedTasks = $GradedTasksTable(this);
  late final $TaskScoresTable taskScores = $TaskScoresTable(this);
  late final $RubricRatingsTable rubricRatings = $RubricRatingsTable(this);
  late final $AttendanceSessionsTable attendanceSessions =
      $AttendanceSessionsTable(this);
  late final $AttendanceMarksTable attendanceMarks = $AttendanceMarksTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    schoolClasses,
    students,
    exams,
    examResults,
    recordNames,
    recordPlacements,
    settings,
    gradedTasks,
    taskScores,
    rubricRatings,
    attendanceSessions,
    attendanceMarks,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'school_classes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('students', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'school_classes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exams', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exams',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exam_results', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'school_classes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('record_names', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exams',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('record_placements', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'school_classes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('graded_tasks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'graded_tasks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('task_scores', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'graded_tasks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('rubric_ratings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'school_classes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attendance_sessions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'attendance_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attendance_marks', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$SchoolClassesTableCreateCompanionBuilder =
    SchoolClassesCompanion Function({
      required String id,
      required String name,
      required DateTime createdAt,
      Value<String?> gradingPolicy,
      Value<String?> subjectGroup,
      Value<String?> customScheme,
      Value<int> openPeriods,
      Value<String?> subject,
      Value<String?> section,
      Value<String?> gradeLevel,
      Value<int> rowid,
    });
typedef $$SchoolClassesTableUpdateCompanionBuilder =
    SchoolClassesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<DateTime> createdAt,
      Value<String?> gradingPolicy,
      Value<String?> subjectGroup,
      Value<String?> customScheme,
      Value<int> openPeriods,
      Value<String?> subject,
      Value<String?> section,
      Value<String?> gradeLevel,
      Value<int> rowid,
    });

final class $$SchoolClassesTableReferences
    extends BaseReferences<_$AppDatabase, $SchoolClassesTable, ClassRow> {
  $$SchoolClassesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$StudentsTable, List<StudentRow>>
  _studentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.students,
    aliasName: 'school_classes__id__students__class_id',
  );

  $$StudentsTableProcessedTableManager get studentsRefs {
    final manager = $$StudentsTableTableManager(
      $_db,
      $_db.students,
    ).filter((f) => f.classId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_studentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExamsTable, List<ExamRow>> _examsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.exams,
    aliasName: 'school_classes__id__exams__class_id',
  );

  $$ExamsTableProcessedTableManager get examsRefs {
    final manager = $$ExamsTableTableManager(
      $_db,
      $_db.exams,
    ).filter((f) => f.classId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_examsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecordNamesTable, List<RecordNameRow>>
  _recordNamesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recordNames,
    aliasName: 'school_classes__id__record_names__class_id',
  );

  $$RecordNamesTableProcessedTableManager get recordNamesRefs {
    final manager = $$RecordNamesTableTableManager(
      $_db,
      $_db.recordNames,
    ).filter((f) => f.classId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_recordNamesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GradedTasksTable, List<GradedTaskRow>>
  _gradedTasksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.gradedTasks,
    aliasName: 'school_classes__id__graded_tasks__class_id',
  );

  $$GradedTasksTableProcessedTableManager get gradedTasksRefs {
    final manager = $$GradedTasksTableTableManager(
      $_db,
      $_db.gradedTasks,
    ).filter((f) => f.classId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_gradedTasksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $AttendanceSessionsTable,
    List<AttendanceSessionRow>
  >
  _attendanceSessionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.attendanceSessions,
        aliasName: 'school_classes__id__attendance_sessions__class_id',
      );

  $$AttendanceSessionsTableProcessedTableManager get attendanceSessionsRefs {
    final manager = $$AttendanceSessionsTableTableManager(
      $_db,
      $_db.attendanceSessions,
    ).filter((f) => f.classId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _attendanceSessionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SchoolClassesTableFilterComposer
    extends Composer<_$AppDatabase, $SchoolClassesTable> {
  $$SchoolClassesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gradingPolicy => $composableBuilder(
    column: $table.gradingPolicy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectGroup => $composableBuilder(
    column: $table.subjectGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customScheme => $composableBuilder(
    column: $table.customScheme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openPeriods => $composableBuilder(
    column: $table.openPeriods,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gradeLevel => $composableBuilder(
    column: $table.gradeLevel,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> studentsRefs(
    Expression<bool> Function($$StudentsTableFilterComposer f) f,
  ) {
    final $$StudentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableFilterComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> examsRefs(
    Expression<bool> Function($$ExamsTableFilterComposer f) f,
  ) {
    final $$ExamsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableFilterComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recordNamesRefs(
    Expression<bool> Function($$RecordNamesTableFilterComposer f) f,
  ) {
    final $$RecordNamesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recordNames,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordNamesTableFilterComposer(
            $db: $db,
            $table: $db.recordNames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> gradedTasksRefs(
    Expression<bool> Function($$GradedTasksTableFilterComposer f) f,
  ) {
    final $$GradedTasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gradedTasks,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GradedTasksTableFilterComposer(
            $db: $db,
            $table: $db.gradedTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attendanceSessionsRefs(
    Expression<bool> Function($$AttendanceSessionsTableFilterComposer f) f,
  ) {
    final $$AttendanceSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attendanceSessions,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttendanceSessionsTableFilterComposer(
            $db: $db,
            $table: $db.attendanceSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SchoolClassesTableOrderingComposer
    extends Composer<_$AppDatabase, $SchoolClassesTable> {
  $$SchoolClassesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gradingPolicy => $composableBuilder(
    column: $table.gradingPolicy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectGroup => $composableBuilder(
    column: $table.subjectGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customScheme => $composableBuilder(
    column: $table.customScheme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openPeriods => $composableBuilder(
    column: $table.openPeriods,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gradeLevel => $composableBuilder(
    column: $table.gradeLevel,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SchoolClassesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SchoolClassesTable> {
  $$SchoolClassesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get gradingPolicy => $composableBuilder(
    column: $table.gradingPolicy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subjectGroup => $composableBuilder(
    column: $table.subjectGroup,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customScheme => $composableBuilder(
    column: $table.customScheme,
    builder: (column) => column,
  );

  GeneratedColumn<int> get openPeriods => $composableBuilder(
    column: $table.openPeriods,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<String> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<String> get gradeLevel => $composableBuilder(
    column: $table.gradeLevel,
    builder: (column) => column,
  );

  Expression<T> studentsRefs<T extends Object>(
    Expression<T> Function($$StudentsTableAnnotationComposer a) f,
  ) {
    final $$StudentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.students,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudentsTableAnnotationComposer(
            $db: $db,
            $table: $db.students,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> examsRefs<T extends Object>(
    Expression<T> Function($$ExamsTableAnnotationComposer a) f,
  ) {
    final $$ExamsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableAnnotationComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recordNamesRefs<T extends Object>(
    Expression<T> Function($$RecordNamesTableAnnotationComposer a) f,
  ) {
    final $$RecordNamesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recordNames,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordNamesTableAnnotationComposer(
            $db: $db,
            $table: $db.recordNames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> gradedTasksRefs<T extends Object>(
    Expression<T> Function($$GradedTasksTableAnnotationComposer a) f,
  ) {
    final $$GradedTasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.gradedTasks,
      getReferencedColumn: (t) => t.classId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GradedTasksTableAnnotationComposer(
            $db: $db,
            $table: $db.gradedTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attendanceSessionsRefs<T extends Object>(
    Expression<T> Function($$AttendanceSessionsTableAnnotationComposer a) f,
  ) {
    final $$AttendanceSessionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.attendanceSessions,
          getReferencedColumn: (t) => t.classId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AttendanceSessionsTableAnnotationComposer(
                $db: $db,
                $table: $db.attendanceSessions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SchoolClassesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SchoolClassesTable,
          ClassRow,
          $$SchoolClassesTableFilterComposer,
          $$SchoolClassesTableOrderingComposer,
          $$SchoolClassesTableAnnotationComposer,
          $$SchoolClassesTableCreateCompanionBuilder,
          $$SchoolClassesTableUpdateCompanionBuilder,
          (ClassRow, $$SchoolClassesTableReferences),
          ClassRow,
          PrefetchHooks Function({
            bool studentsRefs,
            bool examsRefs,
            bool recordNamesRefs,
            bool gradedTasksRefs,
            bool attendanceSessionsRefs,
          })
        > {
  $$SchoolClassesTableTableManager(_$AppDatabase db, $SchoolClassesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SchoolClassesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SchoolClassesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SchoolClassesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> gradingPolicy = const Value.absent(),
                Value<String?> subjectGroup = const Value.absent(),
                Value<String?> customScheme = const Value.absent(),
                Value<int> openPeriods = const Value.absent(),
                Value<String?> subject = const Value.absent(),
                Value<String?> section = const Value.absent(),
                Value<String?> gradeLevel = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SchoolClassesCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
                gradingPolicy: gradingPolicy,
                subjectGroup: subjectGroup,
                customScheme: customScheme,
                openPeriods: openPeriods,
                subject: subject,
                section: section,
                gradeLevel: gradeLevel,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required DateTime createdAt,
                Value<String?> gradingPolicy = const Value.absent(),
                Value<String?> subjectGroup = const Value.absent(),
                Value<String?> customScheme = const Value.absent(),
                Value<int> openPeriods = const Value.absent(),
                Value<String?> subject = const Value.absent(),
                Value<String?> section = const Value.absent(),
                Value<String?> gradeLevel = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SchoolClassesCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
                gradingPolicy: gradingPolicy,
                subjectGroup: subjectGroup,
                customScheme: customScheme,
                openPeriods: openPeriods,
                subject: subject,
                section: section,
                gradeLevel: gradeLevel,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SchoolClassesTable, ClassRow>(table),
                  $$SchoolClassesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                studentsRefs = false,
                examsRefs = false,
                recordNamesRefs = false,
                gradedTasksRefs = false,
                attendanceSessionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (studentsRefs) db.students,
                    if (examsRefs) db.exams,
                    if (recordNamesRefs) db.recordNames,
                    if (gradedTasksRefs) db.gradedTasks,
                    if (attendanceSessionsRefs) db.attendanceSessions,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (studentsRefs)
                        await $_getPrefetchedDataByColumns<
                          ClassRow,
                          $SchoolClassesTable,
                          StudentRow,
                          $StudentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SchoolClassesTableReferences
                              ._studentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SchoolClassesTableReferences(
                                db,
                                table,
                                p0,
                              ).studentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'class_id',
                          typedResults: items,
                        ),
                      if (examsRefs)
                        await $_getPrefetchedDataByColumns<
                          ClassRow,
                          $SchoolClassesTable,
                          ExamRow,
                          $ExamsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SchoolClassesTableReferences
                              ._examsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SchoolClassesTableReferences(
                                db,
                                table,
                                p0,
                              ).examsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'class_id',
                          typedResults: items,
                        ),
                      if (recordNamesRefs)
                        await $_getPrefetchedDataByColumns<
                          ClassRow,
                          $SchoolClassesTable,
                          RecordNameRow,
                          $RecordNamesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SchoolClassesTableReferences
                              ._recordNamesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SchoolClassesTableReferences(
                                db,
                                table,
                                p0,
                              ).recordNamesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'class_id',
                          typedResults: items,
                        ),
                      if (gradedTasksRefs)
                        await $_getPrefetchedDataByColumns<
                          ClassRow,
                          $SchoolClassesTable,
                          GradedTaskRow,
                          $GradedTasksTable
                        >(
                          currentTable: table,
                          referencedTable: $$SchoolClassesTableReferences
                              ._gradedTasksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SchoolClassesTableReferences(
                                db,
                                table,
                                p0,
                              ).gradedTasksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'class_id',
                          typedResults: items,
                        ),
                      if (attendanceSessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ClassRow,
                          $SchoolClassesTable,
                          AttendanceSessionRow,
                          $AttendanceSessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SchoolClassesTableReferences
                              ._attendanceSessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SchoolClassesTableReferences(
                                db,
                                table,
                                p0,
                              ).attendanceSessionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'class_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SchoolClassesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SchoolClassesTable,
      ClassRow,
      $$SchoolClassesTableFilterComposer,
      $$SchoolClassesTableOrderingComposer,
      $$SchoolClassesTableAnnotationComposer,
      $$SchoolClassesTableCreateCompanionBuilder,
      $$SchoolClassesTableUpdateCompanionBuilder,
      (ClassRow, $$SchoolClassesTableReferences),
      ClassRow,
      PrefetchHooks Function({
        bool studentsRefs,
        bool examsRefs,
        bool recordNamesRefs,
        bool gradedTasksRefs,
        bool attendanceSessionsRefs,
      })
    >;
typedef $$StudentsTableCreateCompanionBuilder = StudentsCompanion Function({
  required String classId,
  required int number,
  required String name,
  Value<String> accessCode,
  Value<String?> studentId,
  Value<String?> email,
  Value<int> rowid,
});
typedef $$StudentsTableUpdateCompanionBuilder = StudentsCompanion Function({
  Value<String> classId,
  Value<int> number,
  Value<String> name,
  Value<String> accessCode,
  Value<String?> studentId,
  Value<String?> email,
  Value<int> rowid,
});

final class $$StudentsTableReferences
    extends BaseReferences<_$AppDatabase, $StudentsTable, StudentRow> {
  $$StudentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SchoolClassesTable _classIdTable(_$AppDatabase db) =>
      db.schoolClasses.createAlias('students__class_id__school_classes__id');

  $$SchoolClassesTableProcessedTableManager get classId {
    final $_column = $_itemColumn<String>('class_id')!;

    final manager = $$SchoolClassesTableTableManager(
      $_db,
      $_db.schoolClasses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_classIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StudentsTableFilterComposer
    extends Composer<_$AppDatabase, $StudentsTable> {
  $$StudentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessCode => $composableBuilder(
    column: $table.accessCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get studentId => $composableBuilder(
    column: $table.studentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  $$SchoolClassesTableFilterComposer get classId {
    final $$SchoolClassesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableFilterComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudentsTable> {
  $$StudentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessCode => $composableBuilder(
    column: $table.accessCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get studentId => $composableBuilder(
    column: $table.studentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  $$SchoolClassesTableOrderingComposer get classId {
    final $$SchoolClassesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableOrderingComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudentsTable> {
  $$StudentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get accessCode => $composableBuilder(
    column: $table.accessCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get studentId =>
      $composableBuilder(column: $table.studentId, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  $$SchoolClassesTableAnnotationComposer get classId {
    final $$SchoolClassesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableAnnotationComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudentsTable,
          StudentRow,
          $$StudentsTableFilterComposer,
          $$StudentsTableOrderingComposer,
          $$StudentsTableAnnotationComposer,
          $$StudentsTableCreateCompanionBuilder,
          $$StudentsTableUpdateCompanionBuilder,
          (StudentRow, $$StudentsTableReferences),
          StudentRow,
          PrefetchHooks Function({bool classId})
        > {
  $$StudentsTableTableManager(_$AppDatabase db, $StudentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> classId = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> accessCode = const Value.absent(),
                Value<String?> studentId = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StudentsCompanion(
                classId: classId,
                number: number,
                name: name,
                accessCode: accessCode,
                studentId: studentId,
                email: email,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String classId,
                required int number,
                required String name,
                Value<String> accessCode = const Value.absent(),
                Value<String?> studentId = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StudentsCompanion.insert(
                classId: classId,
                number: number,
                name: name,
                accessCode: accessCode,
                studentId: studentId,
                email: email,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudentsTable, StudentRow>(table),
                  $$StudentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({classId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (classId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.classId,
                        referencedTable: $$StudentsTableReferences
                            ._classIdTable(db),
                        referencedColumn: $$StudentsTableReferences
                            ._classIdTable(db)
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
        ),
      );
}

typedef $$StudentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudentsTable,
      StudentRow,
      $$StudentsTableFilterComposer,
      $$StudentsTableOrderingComposer,
      $$StudentsTableAnnotationComposer,
      $$StudentsTableCreateCompanionBuilder,
      $$StudentsTableUpdateCompanionBuilder,
      (StudentRow, $$StudentsTableReferences),
      StudentRow,
      PrefetchHooks Function({bool classId})
    >;
typedef $$ExamsTableCreateCompanionBuilder = ExamsCompanion Function({
  required String id,
  required String classId,
  required String title,
  required int questionCount,
  required int choiceCount,
  required List<int?> answerKey,
  required DateTime createdAt,
  Value<int?> gradingPeriod,
  Value<String?> gradeCategory,
  Value<int> rowid,
});
typedef $$ExamsTableUpdateCompanionBuilder = ExamsCompanion Function({
  Value<String> id,
  Value<String> classId,
  Value<String> title,
  Value<int> questionCount,
  Value<int> choiceCount,
  Value<List<int?>> answerKey,
  Value<DateTime> createdAt,
  Value<int?> gradingPeriod,
  Value<String?> gradeCategory,
  Value<int> rowid,
});

final class $$ExamsTableReferences
    extends BaseReferences<_$AppDatabase, $ExamsTable, ExamRow> {
  $$ExamsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SchoolClassesTable _classIdTable(_$AppDatabase db) =>
      db.schoolClasses.createAlias('exams__class_id__school_classes__id');

  $$SchoolClassesTableProcessedTableManager get classId {
    final $_column = $_itemColumn<String>('class_id')!;

    final manager = $$SchoolClassesTableTableManager(
      $_db,
      $_db.schoolClasses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_classIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ExamResultsTable, List<ResultRow>>
  _examResultsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.examResults,
    aliasName: 'exams__id__exam_results__exam_id',
  );

  $$ExamResultsTableProcessedTableManager get examResultsRefs {
    final manager = $$ExamResultsTableTableManager(
      $_db,
      $_db.examResults,
    ).filter((f) => f.examId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_examResultsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecordPlacementsTable, List<RecordPlacementRow>>
  _recordPlacementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recordPlacements,
    aliasName: 'exams__id__record_placements__exam_id',
  );

  $$RecordPlacementsTableProcessedTableManager get recordPlacementsRefs {
    final manager = $$RecordPlacementsTableTableManager(
      $_db,
      $_db.recordPlacements,
    ).filter((f) => f.examId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _recordPlacementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExamsTableFilterComposer extends Composer<_$AppDatabase, $ExamsTable> {
  $$ExamsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get choiceCount => $composableBuilder(
    column: $table.choiceCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<int?>, List<int>, String> get answerKey =>
      $composableBuilder(
        column: $table.answerKey,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gradingPeriod => $composableBuilder(
    column: $table.gradingPeriod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gradeCategory => $composableBuilder(
    column: $table.gradeCategory,
    builder: (column) => ColumnFilters(column),
  );

  $$SchoolClassesTableFilterComposer get classId {
    final $$SchoolClassesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableFilterComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> examResultsRefs(
    Expression<bool> Function($$ExamResultsTableFilterComposer f) f,
  ) {
    final $$ExamResultsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examResults,
      getReferencedColumn: (t) => t.examId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamResultsTableFilterComposer(
            $db: $db,
            $table: $db.examResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recordPlacementsRefs(
    Expression<bool> Function($$RecordPlacementsTableFilterComposer f) f,
  ) {
    final $$RecordPlacementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recordPlacements,
      getReferencedColumn: (t) => t.examId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordPlacementsTableFilterComposer(
            $db: $db,
            $table: $db.recordPlacements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExamsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExamsTable> {
  $$ExamsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get choiceCount => $composableBuilder(
    column: $table.choiceCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answerKey => $composableBuilder(
    column: $table.answerKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gradingPeriod => $composableBuilder(
    column: $table.gradingPeriod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gradeCategory => $composableBuilder(
    column: $table.gradeCategory,
    builder: (column) => ColumnOrderings(column),
  );

  $$SchoolClassesTableOrderingComposer get classId {
    final $$SchoolClassesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableOrderingComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExamsTable> {
  $$ExamsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get choiceCount => $composableBuilder(
    column: $table.choiceCount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<int?>, String> get answerKey =>
      $composableBuilder(column: $table.answerKey, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get gradingPeriod => $composableBuilder(
    column: $table.gradingPeriod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gradeCategory => $composableBuilder(
    column: $table.gradeCategory,
    builder: (column) => column,
  );

  $$SchoolClassesTableAnnotationComposer get classId {
    final $$SchoolClassesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableAnnotationComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> examResultsRefs<T extends Object>(
    Expression<T> Function($$ExamResultsTableAnnotationComposer a) f,
  ) {
    final $$ExamResultsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examResults,
      getReferencedColumn: (t) => t.examId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamResultsTableAnnotationComposer(
            $db: $db,
            $table: $db.examResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recordPlacementsRefs<T extends Object>(
    Expression<T> Function($$RecordPlacementsTableAnnotationComposer a) f,
  ) {
    final $$RecordPlacementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recordPlacements,
      getReferencedColumn: (t) => t.examId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordPlacementsTableAnnotationComposer(
            $db: $db,
            $table: $db.recordPlacements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExamsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExamsTable,
          ExamRow,
          $$ExamsTableFilterComposer,
          $$ExamsTableOrderingComposer,
          $$ExamsTableAnnotationComposer,
          $$ExamsTableCreateCompanionBuilder,
          $$ExamsTableUpdateCompanionBuilder,
          (ExamRow, $$ExamsTableReferences),
          ExamRow,
          PrefetchHooks Function({
            bool classId,
            bool examResultsRefs,
            bool recordPlacementsRefs,
          })
        > {
  $$ExamsTableTableManager(_$AppDatabase db, $ExamsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> classId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> questionCount = const Value.absent(),
                Value<int> choiceCount = const Value.absent(),
                Value<List<int?>> answerKey = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int?> gradingPeriod = const Value.absent(),
                Value<String?> gradeCategory = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamsCompanion(
                id: id,
                classId: classId,
                title: title,
                questionCount: questionCount,
                choiceCount: choiceCount,
                answerKey: answerKey,
                createdAt: createdAt,
                gradingPeriod: gradingPeriod,
                gradeCategory: gradeCategory,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String classId,
                required String title,
                required int questionCount,
                required int choiceCount,
                required List<int?> answerKey,
                required DateTime createdAt,
                Value<int?> gradingPeriod = const Value.absent(),
                Value<String?> gradeCategory = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamsCompanion.insert(
                id: id,
                classId: classId,
                title: title,
                questionCount: questionCount,
                choiceCount: choiceCount,
                answerKey: answerKey,
                createdAt: createdAt,
                gradingPeriod: gradingPeriod,
                gradeCategory: gradeCategory,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamsTable, ExamRow>(table),
                  $$ExamsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                classId = false,
                examResultsRefs = false,
                recordPlacementsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (examResultsRefs) db.examResults,
                    if (recordPlacementsRefs) db.recordPlacements,
                  ],
                  addJoins:
                      <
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
                          dynamic
                        >
                      >(state) {
                        if (classId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.classId,
                            referencedTable: $$ExamsTableReferences
                                ._classIdTable(db),
                            referencedColumn: $$ExamsTableReferences
                                ._classIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (examResultsRefs)
                        await $_getPrefetchedDataByColumns<
                          ExamRow,
                          $ExamsTable,
                          ResultRow,
                          $ExamResultsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamsTableReferences
                              ._examResultsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamsTableReferences(
                                db,
                                table,
                                p0,
                              ).examResultsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exam_id',
                          typedResults: items,
                        ),
                      if (recordPlacementsRefs)
                        await $_getPrefetchedDataByColumns<
                          ExamRow,
                          $ExamsTable,
                          RecordPlacementRow,
                          $RecordPlacementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExamsTableReferences
                              ._recordPlacementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamsTableReferences(
                                db,
                                table,
                                p0,
                              ).recordPlacementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exam_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExamsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExamsTable,
      ExamRow,
      $$ExamsTableFilterComposer,
      $$ExamsTableOrderingComposer,
      $$ExamsTableAnnotationComposer,
      $$ExamsTableCreateCompanionBuilder,
      $$ExamsTableUpdateCompanionBuilder,
      (ExamRow, $$ExamsTableReferences),
      ExamRow,
      PrefetchHooks Function({
        bool classId,
        bool examResultsRefs,
        bool recordPlacementsRefs,
      })
    >;
typedef $$ExamResultsTableCreateCompanionBuilder =
    ExamResultsCompanion Function({
      required String examId,
      required int studentNumber,
      required List<int?> answers,
      required DateTime scannedAt,
      Value<int> rowid,
    });
typedef $$ExamResultsTableUpdateCompanionBuilder =
    ExamResultsCompanion Function({
      Value<String> examId,
      Value<int> studentNumber,
      Value<List<int?>> answers,
      Value<DateTime> scannedAt,
      Value<int> rowid,
    });

final class $$ExamResultsTableReferences
    extends BaseReferences<_$AppDatabase, $ExamResultsTable, ResultRow> {
  $$ExamResultsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ExamsTable _examIdTable(_$AppDatabase db) =>
      db.exams.createAlias('exam_results__exam_id__exams__id');

  $$ExamsTableProcessedTableManager get examId {
    final $_column = $_itemColumn<String>('exam_id')!;

    final manager = $$ExamsTableTableManager(
      $_db,
      $_db.exams,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_examIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExamResultsTableFilterComposer
    extends Composer<_$AppDatabase, $ExamResultsTable> {
  $$ExamResultsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get studentNumber => $composableBuilder(
    column: $table.studentNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<int?>, List<int>, String> get answers =>
      $composableBuilder(
        column: $table.answers,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get scannedAt => $composableBuilder(
    column: $table.scannedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ExamsTableFilterComposer get examId {
    final $$ExamsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableFilterComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamResultsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExamResultsTable> {
  $$ExamResultsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get studentNumber => $composableBuilder(
    column: $table.studentNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answers => $composableBuilder(
    column: $table.answers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scannedAt => $composableBuilder(
    column: $table.scannedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExamsTableOrderingComposer get examId {
    final $$ExamsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableOrderingComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamResultsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExamResultsTable> {
  $$ExamResultsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get studentNumber => $composableBuilder(
    column: $table.studentNumber,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<int?>, String> get answers =>
      $composableBuilder(column: $table.answers, builder: (column) => column);

  GeneratedColumn<DateTime> get scannedAt =>
      $composableBuilder(column: $table.scannedAt, builder: (column) => column);

  $$ExamsTableAnnotationComposer get examId {
    final $$ExamsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableAnnotationComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamResultsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExamResultsTable,
          ResultRow,
          $$ExamResultsTableFilterComposer,
          $$ExamResultsTableOrderingComposer,
          $$ExamResultsTableAnnotationComposer,
          $$ExamResultsTableCreateCompanionBuilder,
          $$ExamResultsTableUpdateCompanionBuilder,
          (ResultRow, $$ExamResultsTableReferences),
          ResultRow,
          PrefetchHooks Function({bool examId})
        > {
  $$ExamResultsTableTableManager(_$AppDatabase db, $ExamResultsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamResultsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamResultsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamResultsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> examId = const Value.absent(),
                Value<int> studentNumber = const Value.absent(),
                Value<List<int?>> answers = const Value.absent(),
                Value<DateTime> scannedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamResultsCompanion(
                examId: examId,
                studentNumber: studentNumber,
                answers: answers,
                scannedAt: scannedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String examId,
                required int studentNumber,
                required List<int?> answers,
                required DateTime scannedAt,
                Value<int> rowid = const Value.absent(),
              }) => ExamResultsCompanion.insert(
                examId: examId,
                studentNumber: studentNumber,
                answers: answers,
                scannedAt: scannedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamResultsTable, ResultRow>(table),
                  $$ExamResultsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({examId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (examId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.examId,
                        referencedTable: $$ExamResultsTableReferences
                            ._examIdTable(db),
                        referencedColumn: $$ExamResultsTableReferences
                            ._examIdTable(db)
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
        ),
      );
}

typedef $$ExamResultsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExamResultsTable,
      ResultRow,
      $$ExamResultsTableFilterComposer,
      $$ExamResultsTableOrderingComposer,
      $$ExamResultsTableAnnotationComposer,
      $$ExamResultsTableCreateCompanionBuilder,
      $$ExamResultsTableUpdateCompanionBuilder,
      (ResultRow, $$ExamResultsTableReferences),
      ResultRow,
      PrefetchHooks Function({bool examId})
    >;
typedef $$RecordNamesTableCreateCompanionBuilder =
    RecordNamesCompanion Function({
      required String classId,
      required int studentNumber,
      required String studentName,
      required String recordName,
      Value<int> rowid,
    });
typedef $$RecordNamesTableUpdateCompanionBuilder =
    RecordNamesCompanion Function({
      Value<String> classId,
      Value<int> studentNumber,
      Value<String> studentName,
      Value<String> recordName,
      Value<int> rowid,
    });

final class $$RecordNamesTableReferences
    extends BaseReferences<_$AppDatabase, $RecordNamesTable, RecordNameRow> {
  $$RecordNamesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SchoolClassesTable _classIdTable(_$AppDatabase db) => db.schoolClasses
      .createAlias('record_names__class_id__school_classes__id');

  $$SchoolClassesTableProcessedTableManager get classId {
    final $_column = $_itemColumn<String>('class_id')!;

    final manager = $$SchoolClassesTableTableManager(
      $_db,
      $_db.schoolClasses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_classIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecordNamesTableFilterComposer
    extends Composer<_$AppDatabase, $RecordNamesTable> {
  $$RecordNamesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get studentNumber => $composableBuilder(
    column: $table.studentNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get studentName => $composableBuilder(
    column: $table.studentName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordName => $composableBuilder(
    column: $table.recordName,
    builder: (column) => ColumnFilters(column),
  );

  $$SchoolClassesTableFilterComposer get classId {
    final $$SchoolClassesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableFilterComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordNamesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecordNamesTable> {
  $$RecordNamesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get studentNumber => $composableBuilder(
    column: $table.studentNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get studentName => $composableBuilder(
    column: $table.studentName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordName => $composableBuilder(
    column: $table.recordName,
    builder: (column) => ColumnOrderings(column),
  );

  $$SchoolClassesTableOrderingComposer get classId {
    final $$SchoolClassesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableOrderingComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordNamesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecordNamesTable> {
  $$RecordNamesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get studentNumber => $composableBuilder(
    column: $table.studentNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get studentName => $composableBuilder(
    column: $table.studentName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordName => $composableBuilder(
    column: $table.recordName,
    builder: (column) => column,
  );

  $$SchoolClassesTableAnnotationComposer get classId {
    final $$SchoolClassesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableAnnotationComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordNamesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecordNamesTable,
          RecordNameRow,
          $$RecordNamesTableFilterComposer,
          $$RecordNamesTableOrderingComposer,
          $$RecordNamesTableAnnotationComposer,
          $$RecordNamesTableCreateCompanionBuilder,
          $$RecordNamesTableUpdateCompanionBuilder,
          (RecordNameRow, $$RecordNamesTableReferences),
          RecordNameRow,
          PrefetchHooks Function({bool classId})
        > {
  $$RecordNamesTableTableManager(_$AppDatabase db, $RecordNamesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecordNamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecordNamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecordNamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> classId = const Value.absent(),
                Value<int> studentNumber = const Value.absent(),
                Value<String> studentName = const Value.absent(),
                Value<String> recordName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordNamesCompanion(
                classId: classId,
                studentNumber: studentNumber,
                studentName: studentName,
                recordName: recordName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String classId,
                required int studentNumber,
                required String studentName,
                required String recordName,
                Value<int> rowid = const Value.absent(),
              }) => RecordNamesCompanion.insert(
                classId: classId,
                studentNumber: studentNumber,
                studentName: studentName,
                recordName: recordName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecordNamesTable, RecordNameRow>(table),
                  $$RecordNamesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({classId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (classId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.classId,
                        referencedTable: $$RecordNamesTableReferences
                            ._classIdTable(db),
                        referencedColumn: $$RecordNamesTableReferences
                            ._classIdTable(db)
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
        ),
      );
}

typedef $$RecordNamesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecordNamesTable,
      RecordNameRow,
      $$RecordNamesTableFilterComposer,
      $$RecordNamesTableOrderingComposer,
      $$RecordNamesTableAnnotationComposer,
      $$RecordNamesTableCreateCompanionBuilder,
      $$RecordNamesTableUpdateCompanionBuilder,
      (RecordNameRow, $$RecordNamesTableReferences),
      RecordNameRow,
      PrefetchHooks Function({bool classId})
    >;
typedef $$RecordPlacementsTableCreateCompanionBuilder =
    RecordPlacementsCompanion Function({
      required String examId,
      required String sheetName,
      required int columnIndex,
      required int highestScore,
      Value<int> rowid,
    });
typedef $$RecordPlacementsTableUpdateCompanionBuilder =
    RecordPlacementsCompanion Function({
      Value<String> examId,
      Value<String> sheetName,
      Value<int> columnIndex,
      Value<int> highestScore,
      Value<int> rowid,
    });

final class $$RecordPlacementsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $RecordPlacementsTable,
          RecordPlacementRow
        > {
  $$RecordPlacementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ExamsTable _examIdTable(_$AppDatabase db) =>
      db.exams.createAlias('record_placements__exam_id__exams__id');

  $$ExamsTableProcessedTableManager get examId {
    final $_column = $_itemColumn<String>('exam_id')!;

    final manager = $$ExamsTableTableManager(
      $_db,
      $_db.exams,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_examIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecordPlacementsTableFilterComposer
    extends Composer<_$AppDatabase, $RecordPlacementsTable> {
  $$RecordPlacementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sheetName => $composableBuilder(
    column: $table.sheetName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get columnIndex => $composableBuilder(
    column: $table.columnIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get highestScore => $composableBuilder(
    column: $table.highestScore,
    builder: (column) => ColumnFilters(column),
  );

  $$ExamsTableFilterComposer get examId {
    final $$ExamsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableFilterComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordPlacementsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecordPlacementsTable> {
  $$RecordPlacementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sheetName => $composableBuilder(
    column: $table.sheetName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get columnIndex => $composableBuilder(
    column: $table.columnIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get highestScore => $composableBuilder(
    column: $table.highestScore,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExamsTableOrderingComposer get examId {
    final $$ExamsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableOrderingComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordPlacementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecordPlacementsTable> {
  $$RecordPlacementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sheetName =>
      $composableBuilder(column: $table.sheetName, builder: (column) => column);

  GeneratedColumn<int> get columnIndex => $composableBuilder(
    column: $table.columnIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get highestScore => $composableBuilder(
    column: $table.highestScore,
    builder: (column) => column,
  );

  $$ExamsTableAnnotationComposer get examId {
    final $$ExamsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examId,
      referencedTable: $db.exams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamsTableAnnotationComposer(
            $db: $db,
            $table: $db.exams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordPlacementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecordPlacementsTable,
          RecordPlacementRow,
          $$RecordPlacementsTableFilterComposer,
          $$RecordPlacementsTableOrderingComposer,
          $$RecordPlacementsTableAnnotationComposer,
          $$RecordPlacementsTableCreateCompanionBuilder,
          $$RecordPlacementsTableUpdateCompanionBuilder,
          (RecordPlacementRow, $$RecordPlacementsTableReferences),
          RecordPlacementRow,
          PrefetchHooks Function({bool examId})
        > {
  $$RecordPlacementsTableTableManager(
    _$AppDatabase db,
    $RecordPlacementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecordPlacementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecordPlacementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecordPlacementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> examId = const Value.absent(),
                Value<String> sheetName = const Value.absent(),
                Value<int> columnIndex = const Value.absent(),
                Value<int> highestScore = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordPlacementsCompanion(
                examId: examId,
                sheetName: sheetName,
                columnIndex: columnIndex,
                highestScore: highestScore,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String examId,
                required String sheetName,
                required int columnIndex,
                required int highestScore,
                Value<int> rowid = const Value.absent(),
              }) => RecordPlacementsCompanion.insert(
                examId: examId,
                sheetName: sheetName,
                columnIndex: columnIndex,
                highestScore: highestScore,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecordPlacementsTable, RecordPlacementRow>(
                    table,
                  ),
                  $$RecordPlacementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({examId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (examId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.examId,
                        referencedTable: $$RecordPlacementsTableReferences
                            ._examIdTable(db),
                        referencedColumn: $$RecordPlacementsTableReferences
                            ._examIdTable(db)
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
        ),
      );
}

typedef $$RecordPlacementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecordPlacementsTable,
      RecordPlacementRow,
      $$RecordPlacementsTableFilterComposer,
      $$RecordPlacementsTableOrderingComposer,
      $$RecordPlacementsTableAnnotationComposer,
      $$RecordPlacementsTableCreateCompanionBuilder,
      $$RecordPlacementsTableUpdateCompanionBuilder,
      (RecordPlacementRow, $$RecordPlacementsTableReferences),
      RecordPlacementRow,
      PrefetchHooks Function({bool examId})
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$GradedTasksTableCreateCompanionBuilder =
    GradedTasksCompanion Function({
      required String id,
      required String classId,
      required String title,
      required double highestScore,
      required int gradingPeriod,
      required String gradeCategory,
      required DateTime createdAt,
      Value<String?> criteria,
      Value<int> rowid,
    });
typedef $$GradedTasksTableUpdateCompanionBuilder =
    GradedTasksCompanion Function({
      Value<String> id,
      Value<String> classId,
      Value<String> title,
      Value<double> highestScore,
      Value<int> gradingPeriod,
      Value<String> gradeCategory,
      Value<DateTime> createdAt,
      Value<String?> criteria,
      Value<int> rowid,
    });

final class $$GradedTasksTableReferences
    extends BaseReferences<_$AppDatabase, $GradedTasksTable, GradedTaskRow> {
  $$GradedTasksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SchoolClassesTable _classIdTable(_$AppDatabase db) => db.schoolClasses
      .createAlias('graded_tasks__class_id__school_classes__id');

  $$SchoolClassesTableProcessedTableManager get classId {
    final $_column = $_itemColumn<String>('class_id')!;

    final manager = $$SchoolClassesTableTableManager(
      $_db,
      $_db.schoolClasses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_classIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TaskScoresTable, List<TaskScoreRow>>
  _taskScoresRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.taskScores,
    aliasName: 'graded_tasks__id__task_scores__task_id',
  );

  $$TaskScoresTableProcessedTableManager get taskScoresRefs {
    final manager = $$TaskScoresTableTableManager(
      $_db,
      $_db.taskScores,
    ).filter((f) => f.taskId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_taskScoresRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RubricRatingsTable, List<RubricRatingRow>>
  _rubricRatingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.rubricRatings,
    aliasName: 'graded_tasks__id__rubric_ratings__task_id',
  );

  $$RubricRatingsTableProcessedTableManager get rubricRatingsRefs {
    final manager = $$RubricRatingsTableTableManager(
      $_db,
      $_db.rubricRatings,
    ).filter((f) => f.taskId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_rubricRatingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GradedTasksTableFilterComposer
    extends Composer<_$AppDatabase, $GradedTasksTable> {
  $$GradedTasksTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get highestScore => $composableBuilder(
    column: $table.highestScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gradingPeriod => $composableBuilder(
    column: $table.gradingPeriod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gradeCategory => $composableBuilder(
    column: $table.gradeCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get criteria => $composableBuilder(
    column: $table.criteria,
    builder: (column) => ColumnFilters(column),
  );

  $$SchoolClassesTableFilterComposer get classId {
    final $$SchoolClassesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableFilterComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> taskScoresRefs(
    Expression<bool> Function($$TaskScoresTableFilterComposer f) f,
  ) {
    final $$TaskScoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskScores,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskScoresTableFilterComposer(
            $db: $db,
            $table: $db.taskScores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> rubricRatingsRefs(
    Expression<bool> Function($$RubricRatingsTableFilterComposer f) f,
  ) {
    final $$RubricRatingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rubricRatings,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RubricRatingsTableFilterComposer(
            $db: $db,
            $table: $db.rubricRatings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GradedTasksTableOrderingComposer
    extends Composer<_$AppDatabase, $GradedTasksTable> {
  $$GradedTasksTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get highestScore => $composableBuilder(
    column: $table.highestScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gradingPeriod => $composableBuilder(
    column: $table.gradingPeriod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gradeCategory => $composableBuilder(
    column: $table.gradeCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get criteria => $composableBuilder(
    column: $table.criteria,
    builder: (column) => ColumnOrderings(column),
  );

  $$SchoolClassesTableOrderingComposer get classId {
    final $$SchoolClassesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableOrderingComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GradedTasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $GradedTasksTable> {
  $$GradedTasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<double> get highestScore => $composableBuilder(
    column: $table.highestScore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get gradingPeriod => $composableBuilder(
    column: $table.gradingPeriod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gradeCategory => $composableBuilder(
    column: $table.gradeCategory,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get criteria =>
      $composableBuilder(column: $table.criteria, builder: (column) => column);

  $$SchoolClassesTableAnnotationComposer get classId {
    final $$SchoolClassesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableAnnotationComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> taskScoresRefs<T extends Object>(
    Expression<T> Function($$TaskScoresTableAnnotationComposer a) f,
  ) {
    final $$TaskScoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskScores,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskScoresTableAnnotationComposer(
            $db: $db,
            $table: $db.taskScores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> rubricRatingsRefs<T extends Object>(
    Expression<T> Function($$RubricRatingsTableAnnotationComposer a) f,
  ) {
    final $$RubricRatingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rubricRatings,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RubricRatingsTableAnnotationComposer(
            $db: $db,
            $table: $db.rubricRatings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GradedTasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GradedTasksTable,
          GradedTaskRow,
          $$GradedTasksTableFilterComposer,
          $$GradedTasksTableOrderingComposer,
          $$GradedTasksTableAnnotationComposer,
          $$GradedTasksTableCreateCompanionBuilder,
          $$GradedTasksTableUpdateCompanionBuilder,
          (GradedTaskRow, $$GradedTasksTableReferences),
          GradedTaskRow,
          PrefetchHooks Function({
            bool classId,
            bool taskScoresRefs,
            bool rubricRatingsRefs,
          })
        > {
  $$GradedTasksTableTableManager(_$AppDatabase db, $GradedTasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GradedTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GradedTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GradedTasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> classId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<double> highestScore = const Value.absent(),
                Value<int> gradingPeriod = const Value.absent(),
                Value<String> gradeCategory = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> criteria = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GradedTasksCompanion(
                id: id,
                classId: classId,
                title: title,
                highestScore: highestScore,
                gradingPeriod: gradingPeriod,
                gradeCategory: gradeCategory,
                createdAt: createdAt,
                criteria: criteria,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String classId,
                required String title,
                required double highestScore,
                required int gradingPeriod,
                required String gradeCategory,
                required DateTime createdAt,
                Value<String?> criteria = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GradedTasksCompanion.insert(
                id: id,
                classId: classId,
                title: title,
                highestScore: highestScore,
                gradingPeriod: gradingPeriod,
                gradeCategory: gradeCategory,
                createdAt: createdAt,
                criteria: criteria,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GradedTasksTable, GradedTaskRow>(table),
                  $$GradedTasksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                classId = false,
                taskScoresRefs = false,
                rubricRatingsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (taskScoresRefs) db.taskScores,
                    if (rubricRatingsRefs) db.rubricRatings,
                  ],
                  addJoins:
                      <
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
                          dynamic
                        >
                      >(state) {
                        if (classId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.classId,
                            referencedTable: $$GradedTasksTableReferences
                                ._classIdTable(db),
                            referencedColumn: $$GradedTasksTableReferences
                                ._classIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (taskScoresRefs)
                        await $_getPrefetchedDataByColumns<
                          GradedTaskRow,
                          $GradedTasksTable,
                          TaskScoreRow,
                          $TaskScoresTable
                        >(
                          currentTable: table,
                          referencedTable: $$GradedTasksTableReferences
                              ._taskScoresRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GradedTasksTableReferences(
                                db,
                                table,
                                p0,
                              ).taskScoresRefs,
                          currentColumn: 'id',
                          referencedColumn: 'task_id',
                          typedResults: items,
                        ),
                      if (rubricRatingsRefs)
                        await $_getPrefetchedDataByColumns<
                          GradedTaskRow,
                          $GradedTasksTable,
                          RubricRatingRow,
                          $RubricRatingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$GradedTasksTableReferences
                              ._rubricRatingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GradedTasksTableReferences(
                                db,
                                table,
                                p0,
                              ).rubricRatingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'task_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$GradedTasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GradedTasksTable,
      GradedTaskRow,
      $$GradedTasksTableFilterComposer,
      $$GradedTasksTableOrderingComposer,
      $$GradedTasksTableAnnotationComposer,
      $$GradedTasksTableCreateCompanionBuilder,
      $$GradedTasksTableUpdateCompanionBuilder,
      (GradedTaskRow, $$GradedTasksTableReferences),
      GradedTaskRow,
      PrefetchHooks Function({
        bool classId,
        bool taskScoresRefs,
        bool rubricRatingsRefs,
      })
    >;
typedef $$TaskScoresTableCreateCompanionBuilder = TaskScoresCompanion Function({
  required String taskId,
  required int studentNumber,
  Value<double?> score,
  Value<int> rowid,
});
typedef $$TaskScoresTableUpdateCompanionBuilder = TaskScoresCompanion Function({
  Value<String> taskId,
  Value<int> studentNumber,
  Value<double?> score,
  Value<int> rowid,
});

final class $$TaskScoresTableReferences
    extends BaseReferences<_$AppDatabase, $TaskScoresTable, TaskScoreRow> {
  $$TaskScoresTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GradedTasksTable _taskIdTable(_$AppDatabase db) =>
      db.gradedTasks.createAlias('task_scores__task_id__graded_tasks__id');

  $$GradedTasksTableProcessedTableManager get taskId {
    final $_column = $_itemColumn<String>('task_id')!;

    final manager = $$GradedTasksTableTableManager(
      $_db,
      $_db.gradedTasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_taskIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TaskScoresTableFilterComposer
    extends Composer<_$AppDatabase, $TaskScoresTable> {
  $$TaskScoresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get studentNumber => $composableBuilder(
    column: $table.studentNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  $$GradedTasksTableFilterComposer get taskId {
    final $$GradedTasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.gradedTasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GradedTasksTableFilterComposer(
            $db: $db,
            $table: $db.gradedTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaskScoresTableOrderingComposer
    extends Composer<_$AppDatabase, $TaskScoresTable> {
  $$TaskScoresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get studentNumber => $composableBuilder(
    column: $table.studentNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  $$GradedTasksTableOrderingComposer get taskId {
    final $$GradedTasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.gradedTasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GradedTasksTableOrderingComposer(
            $db: $db,
            $table: $db.gradedTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaskScoresTableAnnotationComposer
    extends Composer<_$AppDatabase, $TaskScoresTable> {
  $$TaskScoresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get studentNumber => $composableBuilder(
    column: $table.studentNumber,
    builder: (column) => column,
  );

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  $$GradedTasksTableAnnotationComposer get taskId {
    final $$GradedTasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.gradedTasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GradedTasksTableAnnotationComposer(
            $db: $db,
            $table: $db.gradedTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaskScoresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TaskScoresTable,
          TaskScoreRow,
          $$TaskScoresTableFilterComposer,
          $$TaskScoresTableOrderingComposer,
          $$TaskScoresTableAnnotationComposer,
          $$TaskScoresTableCreateCompanionBuilder,
          $$TaskScoresTableUpdateCompanionBuilder,
          (TaskScoreRow, $$TaskScoresTableReferences),
          TaskScoreRow,
          PrefetchHooks Function({bool taskId})
        > {
  $$TaskScoresTableTableManager(_$AppDatabase db, $TaskScoresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaskScoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaskScoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaskScoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> taskId = const Value.absent(),
                Value<int> studentNumber = const Value.absent(),
                Value<double?> score = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskScoresCompanion(
                taskId: taskId,
                studentNumber: studentNumber,
                score: score,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String taskId,
                required int studentNumber,
                Value<double?> score = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskScoresCompanion.insert(
                taskId: taskId,
                studentNumber: studentNumber,
                score: score,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TaskScoresTable, TaskScoreRow>(table),
                  $$TaskScoresTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({taskId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (taskId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.taskId,
                        referencedTable: $$TaskScoresTableReferences
                            ._taskIdTable(db),
                        referencedColumn: $$TaskScoresTableReferences
                            ._taskIdTable(db)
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
        ),
      );
}

typedef $$TaskScoresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TaskScoresTable,
      TaskScoreRow,
      $$TaskScoresTableFilterComposer,
      $$TaskScoresTableOrderingComposer,
      $$TaskScoresTableAnnotationComposer,
      $$TaskScoresTableCreateCompanionBuilder,
      $$TaskScoresTableUpdateCompanionBuilder,
      (TaskScoreRow, $$TaskScoresTableReferences),
      TaskScoreRow,
      PrefetchHooks Function({bool taskId})
    >;
typedef $$RubricRatingsTableCreateCompanionBuilder =
    RubricRatingsCompanion Function({
      required String taskId,
      required int studentNumber,
      required int criterion,
      required double rating,
      Value<int> rowid,
    });
typedef $$RubricRatingsTableUpdateCompanionBuilder =
    RubricRatingsCompanion Function({
      Value<String> taskId,
      Value<int> studentNumber,
      Value<int> criterion,
      Value<double> rating,
      Value<int> rowid,
    });

final class $$RubricRatingsTableReferences
    extends
        BaseReferences<_$AppDatabase, $RubricRatingsTable, RubricRatingRow> {
  $$RubricRatingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GradedTasksTable _taskIdTable(_$AppDatabase db) =>
      db.gradedTasks.createAlias('rubric_ratings__task_id__graded_tasks__id');

  $$GradedTasksTableProcessedTableManager get taskId {
    final $_column = $_itemColumn<String>('task_id')!;

    final manager = $$GradedTasksTableTableManager(
      $_db,
      $_db.gradedTasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_taskIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RubricRatingsTableFilterComposer
    extends Composer<_$AppDatabase, $RubricRatingsTable> {
  $$RubricRatingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get studentNumber => $composableBuilder(
    column: $table.studentNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get criterion => $composableBuilder(
    column: $table.criterion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  $$GradedTasksTableFilterComposer get taskId {
    final $$GradedTasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.gradedTasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GradedTasksTableFilterComposer(
            $db: $db,
            $table: $db.gradedTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RubricRatingsTableOrderingComposer
    extends Composer<_$AppDatabase, $RubricRatingsTable> {
  $$RubricRatingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get studentNumber => $composableBuilder(
    column: $table.studentNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get criterion => $composableBuilder(
    column: $table.criterion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  $$GradedTasksTableOrderingComposer get taskId {
    final $$GradedTasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.gradedTasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GradedTasksTableOrderingComposer(
            $db: $db,
            $table: $db.gradedTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RubricRatingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RubricRatingsTable> {
  $$RubricRatingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get studentNumber => $composableBuilder(
    column: $table.studentNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get criterion =>
      $composableBuilder(column: $table.criterion, builder: (column) => column);

  GeneratedColumn<double> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  $$GradedTasksTableAnnotationComposer get taskId {
    final $$GradedTasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.gradedTasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GradedTasksTableAnnotationComposer(
            $db: $db,
            $table: $db.gradedTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RubricRatingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RubricRatingsTable,
          RubricRatingRow,
          $$RubricRatingsTableFilterComposer,
          $$RubricRatingsTableOrderingComposer,
          $$RubricRatingsTableAnnotationComposer,
          $$RubricRatingsTableCreateCompanionBuilder,
          $$RubricRatingsTableUpdateCompanionBuilder,
          (RubricRatingRow, $$RubricRatingsTableReferences),
          RubricRatingRow,
          PrefetchHooks Function({bool taskId})
        > {
  $$RubricRatingsTableTableManager(_$AppDatabase db, $RubricRatingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RubricRatingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RubricRatingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RubricRatingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> taskId = const Value.absent(),
                Value<int> studentNumber = const Value.absent(),
                Value<int> criterion = const Value.absent(),
                Value<double> rating = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RubricRatingsCompanion(
                taskId: taskId,
                studentNumber: studentNumber,
                criterion: criterion,
                rating: rating,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String taskId,
                required int studentNumber,
                required int criterion,
                required double rating,
                Value<int> rowid = const Value.absent(),
              }) => RubricRatingsCompanion.insert(
                taskId: taskId,
                studentNumber: studentNumber,
                criterion: criterion,
                rating: rating,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RubricRatingsTable, RubricRatingRow>(table),
                  $$RubricRatingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({taskId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (taskId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.taskId,
                        referencedTable: $$RubricRatingsTableReferences
                            ._taskIdTable(db),
                        referencedColumn: $$RubricRatingsTableReferences
                            ._taskIdTable(db)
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
        ),
      );
}

typedef $$RubricRatingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RubricRatingsTable,
      RubricRatingRow,
      $$RubricRatingsTableFilterComposer,
      $$RubricRatingsTableOrderingComposer,
      $$RubricRatingsTableAnnotationComposer,
      $$RubricRatingsTableCreateCompanionBuilder,
      $$RubricRatingsTableUpdateCompanionBuilder,
      (RubricRatingRow, $$RubricRatingsTableReferences),
      RubricRatingRow,
      PrefetchHooks Function({bool taskId})
    >;
typedef $$AttendanceSessionsTableCreateCompanionBuilder =
    AttendanceSessionsCompanion Function({
      required String id,
      required String classId,
      required int gradingPeriod,
      required DateTime date,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$AttendanceSessionsTableUpdateCompanionBuilder =
    AttendanceSessionsCompanion Function({
      Value<String> id,
      Value<String> classId,
      Value<int> gradingPeriod,
      Value<DateTime> date,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$AttendanceSessionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AttendanceSessionsTable,
          AttendanceSessionRow
        > {
  $$AttendanceSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SchoolClassesTable _classIdTable(_$AppDatabase db) => db.schoolClasses
      .createAlias('attendance_sessions__class_id__school_classes__id');

  $$SchoolClassesTableProcessedTableManager get classId {
    final $_column = $_itemColumn<String>('class_id')!;

    final manager = $$SchoolClassesTableTableManager(
      $_db,
      $_db.schoolClasses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_classIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AttendanceMarksTable, List<AttendanceMarkRow>>
  _attendanceMarksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attendanceMarks,
    aliasName: 'attendance_sessions__id__attendance_marks__session_id',
  );

  $$AttendanceMarksTableProcessedTableManager get attendanceMarksRefs {
    final manager = $$AttendanceMarksTableTableManager(
      $_db,
      $_db.attendanceMarks,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _attendanceMarksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AttendanceSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $AttendanceSessionsTable> {
  $$AttendanceSessionsTableFilterComposer({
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

  ColumnFilters<int> get gradingPeriod => $composableBuilder(
    column: $table.gradingPeriod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SchoolClassesTableFilterComposer get classId {
    final $$SchoolClassesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableFilterComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> attendanceMarksRefs(
    Expression<bool> Function($$AttendanceMarksTableFilterComposer f) f,
  ) {
    final $$AttendanceMarksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attendanceMarks,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttendanceMarksTableFilterComposer(
            $db: $db,
            $table: $db.attendanceMarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AttendanceSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttendanceSessionsTable> {
  $$AttendanceSessionsTableOrderingComposer({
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

  ColumnOrderings<int> get gradingPeriod => $composableBuilder(
    column: $table.gradingPeriod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SchoolClassesTableOrderingComposer get classId {
    final $$SchoolClassesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableOrderingComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttendanceSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttendanceSessionsTable> {
  $$AttendanceSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get gradingPeriod => $composableBuilder(
    column: $table.gradingPeriod,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$SchoolClassesTableAnnotationComposer get classId {
    final $$SchoolClassesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.classId,
      referencedTable: $db.schoolClasses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchoolClassesTableAnnotationComposer(
            $db: $db,
            $table: $db.schoolClasses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> attendanceMarksRefs<T extends Object>(
    Expression<T> Function($$AttendanceMarksTableAnnotationComposer a) f,
  ) {
    final $$AttendanceMarksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attendanceMarks,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttendanceMarksTableAnnotationComposer(
            $db: $db,
            $table: $db.attendanceMarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AttendanceSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttendanceSessionsTable,
          AttendanceSessionRow,
          $$AttendanceSessionsTableFilterComposer,
          $$AttendanceSessionsTableOrderingComposer,
          $$AttendanceSessionsTableAnnotationComposer,
          $$AttendanceSessionsTableCreateCompanionBuilder,
          $$AttendanceSessionsTableUpdateCompanionBuilder,
          (AttendanceSessionRow, $$AttendanceSessionsTableReferences),
          AttendanceSessionRow,
          PrefetchHooks Function({bool classId, bool attendanceMarksRefs})
        > {
  $$AttendanceSessionsTableTableManager(
    _$AppDatabase db,
    $AttendanceSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendanceSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttendanceSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttendanceSessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> classId = const Value.absent(),
                Value<int> gradingPeriod = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttendanceSessionsCompanion(
                id: id,
                classId: classId,
                gradingPeriod: gradingPeriod,
                date: date,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String classId,
                required int gradingPeriod,
                required DateTime date,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AttendanceSessionsCompanion.insert(
                id: id,
                classId: classId,
                gradingPeriod: gradingPeriod,
                date: date,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttendanceSessionsTable, AttendanceSessionRow>(
                    table,
                  ),
                  $$AttendanceSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({classId = false, attendanceMarksRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (attendanceMarksRefs) db.attendanceMarks,
                  ],
                  addJoins:
                      <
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
                          dynamic
                        >
                      >(state) {
                        if (classId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.classId,
                            referencedTable: $$AttendanceSessionsTableReferences
                                ._classIdTable(db),
                            referencedColumn:
                                $$AttendanceSessionsTableReferences
                                    ._classIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (attendanceMarksRefs)
                        await $_getPrefetchedDataByColumns<
                          AttendanceSessionRow,
                          $AttendanceSessionsTable,
                          AttendanceMarkRow,
                          $AttendanceMarksTable
                        >(
                          currentTable: table,
                          referencedTable: $$AttendanceSessionsTableReferences
                              ._attendanceMarksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AttendanceSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).attendanceMarksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AttendanceSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttendanceSessionsTable,
      AttendanceSessionRow,
      $$AttendanceSessionsTableFilterComposer,
      $$AttendanceSessionsTableOrderingComposer,
      $$AttendanceSessionsTableAnnotationComposer,
      $$AttendanceSessionsTableCreateCompanionBuilder,
      $$AttendanceSessionsTableUpdateCompanionBuilder,
      (AttendanceSessionRow, $$AttendanceSessionsTableReferences),
      AttendanceSessionRow,
      PrefetchHooks Function({bool classId, bool attendanceMarksRefs})
    >;
typedef $$AttendanceMarksTableCreateCompanionBuilder =
    AttendanceMarksCompanion Function({
      required String sessionId,
      required int studentNumber,
      required String status,
      Value<int> rowid,
    });
typedef $$AttendanceMarksTableUpdateCompanionBuilder =
    AttendanceMarksCompanion Function({
      Value<String> sessionId,
      Value<int> studentNumber,
      Value<String> status,
      Value<int> rowid,
    });

final class $$AttendanceMarksTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AttendanceMarksTable,
          AttendanceMarkRow
        > {
  $$AttendanceMarksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AttendanceSessionsTable _sessionIdTable(_$AppDatabase db) => db
      .attendanceSessions
      .createAlias('attendance_marks__session_id__attendance_sessions__id');

  $$AttendanceSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$AttendanceSessionsTableTableManager(
      $_db,
      $_db.attendanceSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AttendanceMarksTableFilterComposer
    extends Composer<_$AppDatabase, $AttendanceMarksTable> {
  $$AttendanceMarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get studentNumber => $composableBuilder(
    column: $table.studentNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  $$AttendanceSessionsTableFilterComposer get sessionId {
    final $$AttendanceSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.attendanceSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttendanceSessionsTableFilterComposer(
            $db: $db,
            $table: $db.attendanceSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttendanceMarksTableOrderingComposer
    extends Composer<_$AppDatabase, $AttendanceMarksTable> {
  $$AttendanceMarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get studentNumber => $composableBuilder(
    column: $table.studentNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  $$AttendanceSessionsTableOrderingComposer get sessionId {
    final $$AttendanceSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.attendanceSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttendanceSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.attendanceSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttendanceMarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttendanceMarksTable> {
  $$AttendanceMarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get studentNumber => $composableBuilder(
    column: $table.studentNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  $$AttendanceSessionsTableAnnotationComposer get sessionId {
    final $$AttendanceSessionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.attendanceSessions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AttendanceSessionsTableAnnotationComposer(
                $db: $db,
                $table: $db.attendanceSessions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$AttendanceMarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttendanceMarksTable,
          AttendanceMarkRow,
          $$AttendanceMarksTableFilterComposer,
          $$AttendanceMarksTableOrderingComposer,
          $$AttendanceMarksTableAnnotationComposer,
          $$AttendanceMarksTableCreateCompanionBuilder,
          $$AttendanceMarksTableUpdateCompanionBuilder,
          (AttendanceMarkRow, $$AttendanceMarksTableReferences),
          AttendanceMarkRow,
          PrefetchHooks Function({bool sessionId})
        > {
  $$AttendanceMarksTableTableManager(
    _$AppDatabase db,
    $AttendanceMarksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendanceMarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttendanceMarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttendanceMarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<int> studentNumber = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttendanceMarksCompanion(
                sessionId: sessionId,
                studentNumber: studentNumber,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required int studentNumber,
                required String status,
                Value<int> rowid = const Value.absent(),
              }) => AttendanceMarksCompanion.insert(
                sessionId: sessionId,
                studentNumber: studentNumber,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttendanceMarksTable, AttendanceMarkRow>(table),
                  $$AttendanceMarksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$AttendanceMarksTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$AttendanceMarksTableReferences
                            ._sessionIdTable(db)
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
        ),
      );
}

typedef $$AttendanceMarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttendanceMarksTable,
      AttendanceMarkRow,
      $$AttendanceMarksTableFilterComposer,
      $$AttendanceMarksTableOrderingComposer,
      $$AttendanceMarksTableAnnotationComposer,
      $$AttendanceMarksTableCreateCompanionBuilder,
      $$AttendanceMarksTableUpdateCompanionBuilder,
      (AttendanceMarkRow, $$AttendanceMarksTableReferences),
      AttendanceMarkRow,
      PrefetchHooks Function({bool sessionId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SchoolClassesTableTableManager get schoolClasses =>
      $$SchoolClassesTableTableManager(_db, _db.schoolClasses);
  $$StudentsTableTableManager get students =>
      $$StudentsTableTableManager(_db, _db.students);
  $$ExamsTableTableManager get exams =>
      $$ExamsTableTableManager(_db, _db.exams);
  $$ExamResultsTableTableManager get examResults =>
      $$ExamResultsTableTableManager(_db, _db.examResults);
  $$RecordNamesTableTableManager get recordNames =>
      $$RecordNamesTableTableManager(_db, _db.recordNames);
  $$RecordPlacementsTableTableManager get recordPlacements =>
      $$RecordPlacementsTableTableManager(_db, _db.recordPlacements);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$GradedTasksTableTableManager get gradedTasks =>
      $$GradedTasksTableTableManager(_db, _db.gradedTasks);
  $$TaskScoresTableTableManager get taskScores =>
      $$TaskScoresTableTableManager(_db, _db.taskScores);
  $$RubricRatingsTableTableManager get rubricRatings =>
      $$RubricRatingsTableTableManager(_db, _db.rubricRatings);
  $$AttendanceSessionsTableTableManager get attendanceSessions =>
      $$AttendanceSessionsTableTableManager(_db, _db.attendanceSessions);
  $$AttendanceMarksTableTableManager get attendanceMarks =>
      $$AttendanceMarksTableTableManager(_db, _db.attendanceMarks);
}

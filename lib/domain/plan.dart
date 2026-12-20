import 'package:meta/meta.dart';

/// Free vs Pro, as agreed in `docs/pricing.md`. `firestore.rules` checks
/// the same Pro date on the server.

/// How many classes a free account may keep. Pro has no limit.
const kFreeClassLimit = 3;

/// The founding price is sold until this day; admins grant Pro up to it by
/// default.
final kFoundingPriceEnds = DateTime(2027, 7, 31);

/// "Never ends", as the server writes it for lifetime purchases (`NEVER` in
/// `functions/pro.js`).
final _never = DateTime.utc(2100);

/// Where an account's Pro came from.
enum ProSource {
  /// Bought in the App Store or Google Play (written by the server).
  store,

  /// Given by an admin, for testers and school licenses.
  admin,

  /// Bought on the web (written by the server).
  web;

  /// Null for a missing or unknown name, so a newer app's value is skipped.
  static ProSource? parse(Object? name) => values.asNameMap()[name];
}

/// An account's Pro: until when, and where it came from.
@immutable
class ProGrant {
  const ProGrant({required this.until, required this.source});

  /// Pro stops at this moment.
  final DateTime until;
  final ProSource source;

  bool isActiveAt(DateTime now) => now.isBefore(until);

  /// Bought once, for good: there is no end date to show.
  bool get isLifetime => isPaid && !until.isBefore(_never);

  /// Paid for, so only the server (not an admin) may change it while it
  /// lasts.
  bool get isPaid => source != ProSource.admin;

  @override
  bool operator ==(Object other) =>
      other is ProGrant &&
      other.until.isAtSameMomentAs(until) &&
      other.source == source;

  @override
  int get hashCode => Object.hash(until.millisecondsSinceEpoch, source);
}

/// What the signed-in teacher may change, from their plan, whether they
/// are in the browser, and which classes they chose to keep editing.
///
/// Pro: everything. Free on a phone: up to [kFreeClassLimit] classes; with
/// more (after Pro ended), only the ones in [keptClassIds]. Free in the
/// browser: nothing, because the teacher web app is part of Pro.
@immutable
class PlanState {
  const PlanState({
    required this.hasPro,
    this.onWeb = false,
    this.keptClassIds = const {},
  });

  /// A free account on a phone that hasn't chosen classes.
  const PlanState.free() : this(hasPro: false);

  /// A Pro account.
  const PlanState.pro() : this(hasPro: true);

  final bool hasPro;
  final bool onWeb;

  /// The classes a free teacher chose to keep editing when they have more
  /// than [kFreeClassLimit]. Ids of deleted classes may linger here.
  final Set<String> keptClassIds;

  /// Whether one more class may be added to [classCount] classes.
  bool canAddClass(int classCount) =>
      hasPro || (!onWeb && classCount < kFreeClassLimit);

  /// The ids among [classIds] that can be changed. Give [classIds] in a
  /// fixed order, so the same ones are picked every time.
  Set<String> editable(List<String> classIds) {
    if (hasPro) return classIds.toSet();
    if (onWeb) return const {};
    if (classIds.length <= kFreeClassLimit) return classIds.toSet();
    return classIds.where(keptClassIds.contains).take(kFreeClassLimit).toSet();
  }

  /// A free teacher with more classes than the plan allows still has room
  /// to choose which to keep editing.
  bool mustChoose(List<String> classIds) =>
      !hasPro &&
      !onWeb &&
      classIds.length > kFreeClassLimit &&
      editable(classIds).length < kFreeClassLimit;
}

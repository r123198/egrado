import 'package:egrado/domain/plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 17, 9);

  test('Pro is open until its end, then closes', () {
    final pro = ProGrant(
      until: now.add(const Duration(hours: 1)),
      source: ProSource.admin,
    );
    expect(pro.isActiveAt(now), isTrue);
    expect(pro.isActiveAt(now.add(const Duration(hours: 1))), isFalse);
  });

  test('only Pro bought for good is lifetime', () {
    final never = DateTime.utc(2100);
    ProGrant pro(DateTime until, ProSource s) =>
        ProGrant(until: until, source: s);
    expect(pro(never, ProSource.store).isLifetime, isTrue);
    expect(pro(DateTime.utc(2027), ProSource.store).isLifetime, isFalse);
    expect(pro(never, ProSource.admin).isLifetime, isFalse);
  });

  test('store and web Pro are paid; admin Pro is not', () {
    ProGrant from(ProSource s) => ProGrant(until: now, source: s);
    expect(from(ProSource.store).isPaid, isTrue);
    expect(from(ProSource.web).isPaid, isTrue);
    expect(from(ProSource.admin).isPaid, isFalse);
  });

  test('unknown or missing sources read as none', () {
    expect(ProSource.parse('store'), ProSource.store);
    expect(ProSource.parse('gift'), isNull);
    expect(ProSource.parse(null), isNull);
  });

  group('PlanState', () {
    const ids = ['a', 'b', 'c', 'd', 'e'];

    test('a free account stops at the class limit; Pro never does', () {
      expect(kFreeClassLimit, 3);
      const free = PlanState.free();
      expect(free.canAddClass(2), isTrue);
      expect(free.canAddClass(3), isFalse);
      expect(free.canAddClass(8), isFalse);
      expect(const PlanState.pro().canAddClass(50), isTrue);
    });

    test('in the browser only Pro adds or edits classes', () {
      const web = PlanState(hasPro: false, onWeb: true);
      expect(web.canAddClass(0), isFalse);
      expect(web.editable(['a']), isEmpty);
      const webPro = PlanState(hasPro: true, onWeb: true);
      expect(webPro.canAddClass(9), isTrue);
      expect(webPro.editable(ids), ids.toSet());
    });

    test('Pro edits every class', () {
      expect(const PlanState.pro().editable(ids), ids.toSet());
      expect(const PlanState.pro().mustChoose(ids), isFalse);
    });

    test('free with three classes or fewer edits them all', () {
      expect(const PlanState.free().editable(['a', 'b', 'c']), {'a', 'b', 'c'});
      expect(const PlanState.free().mustChoose(['a', 'b', 'c']), isFalse);
    });

    test('free with more edits only the kept ones, after choosing', () {
      expect(const PlanState.free().editable(ids), isEmpty);
      expect(const PlanState.free().mustChoose(ids), isTrue);

      const some = PlanState(hasPro: false, keptClassIds: {'b', 'gone'});
      expect(some.editable(ids), {'b'});
      expect(some.mustChoose(ids), isTrue);

      const done = PlanState(hasPro: false, keptClassIds: {'a', 'c', 'e'});
      expect(done.editable(ids), {'a', 'c', 'e'});
      expect(done.mustChoose(ids), isFalse);
    });

    test('never more than three, even if more were saved', () {
      const many = PlanState(hasPro: false, keptClassIds: {'a', 'b', 'c', 'd'});
      expect(many.editable(ids), hasLength(kFreeClassLimit));
    });
  });
}

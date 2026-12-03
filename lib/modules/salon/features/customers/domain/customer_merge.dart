import 'package:pos/core/utils/phone.dart';
import 'package:pos/modules/salon/features/customers/domain/customer.dart';

/// Web B5: one row per phone number. Records with the same normalized phone
/// are merged: the primary is the one with most visits (then the latest
/// visit); visits and spend are summed, the latest visit and the first
/// non-empty e-mail are kept, the other names become "Also: ...".
/// Records without a phone are never merged. Order of first appearance is
/// kept. Pure, unit tested.
List<Customer> mergeCustomersByPhone(List<Customer> all) {
  final groups = <String, List<Customer>>{};
  final order = <String>[];
  for (final c in all) {
    final key = Phone.normalizePhoneKey(c.phone);
    final k = key.isEmpty ? 'id:${c.id}' : key;
    if (!groups.containsKey(k)) order.add(k);
    (groups[k] ??= []).add(c);
  }
  return [for (final k in order) _merge(groups[k]!)];
}

Customer _merge(List<Customer> g) {
  if (g.length == 1) return g.first;
  final sorted = [...g]
    ..sort((a, b) {
      final v = b.totalVisits.compareTo(a.totalVisits);
      if (v != 0) return v;
      return (b.lastVisit ?? '').compareTo(a.lastVisit ?? '');
    });
  final p = sorted.first;
  final rest = sorted.skip(1).toList();
  String? latest;
  for (final c in g) {
    final v = c.lastVisit;
    if (v != null &&
        v.isNotEmpty &&
        (latest == null || v.compareTo(latest) > 0)) {
      latest = v;
    }
  }
  final email = g
      .map((c) => c.email ?? '')
      .firstWhere((e) => e.trim().isNotEmpty, orElse: () => '');
  final names = <String>[];
  for (final c in rest) {
    final n = c.name.trim();
    if (n.isNotEmpty &&
        n.toLowerCase() != p.name.trim().toLowerCase() &&
        !names.any((x) => x.toLowerCase() == n.toLowerCase())) {
      names.add(n);
    }
  }
  return Customer(
    id: p.id,
    name: p.name,
    phone: p.phone,
    email: email.isEmpty ? null : email,
    gender: p.gender,
    totalVisits: g.fold(0, (a, c) => a + c.totalVisits),
    totalSpent: g.fold<num>(0, (a, c) => a + c.totalSpent),
    lastVisit: latest,
    otherIds: [for (final c in rest) c.id],
    otherNames: names,
  );
}

/// Search over name, other names, e-mail and phone (normalized phone from 3
/// digits on).
bool customerMatches(Customer c, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  if (c.name.toLowerCase().contains(q)) return true;
  if (c.otherNames.any((n) => n.toLowerCase().contains(q))) return true;
  if ((c.email ?? '').toLowerCase().contains(q)) return true;
  if (c.phone.toLowerCase().contains(q)) return true;
  // Normalized phone match only for phone-like queries (>= 6 digits, no
  // letters); the plain substring check above still finds "0771".
  if (Phone.isPhoneQuery(q)) {
    final digits = Phone.digits(q);
    final key = Phone.normalizePhoneKey(c.phone);
    final qKey = Phone.normalizePhoneKey(digits);
    return key.contains(digits) || key.contains(qKey);
  }
  return false;
}

enum CustomerSort { recent, visits, spent, name }

/// Web sorts: recent (last visit), visits, spent, name.
List<Customer> sortCustomers(List<Customer> list, CustomerSort s) {
  final out = [...list];
  switch (s) {
    case CustomerSort.recent:
      out.sort((a, b) => (b.lastVisit ?? '').compareTo(a.lastVisit ?? ''));
    case CustomerSort.visits:
      out.sort((a, b) => b.totalVisits.compareTo(a.totalVisits));
    case CustomerSort.spent:
      out.sort((a, b) => b.totalSpent.compareTo(a.totalSpent));
    case CustomerSort.name:
      out.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }
  return out;
}

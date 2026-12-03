/// Short lists (first 100, active only) used by pickers in Appointments and
/// POS Terminal. Same limit as the web (docs/WEB_REFERENCE.md §3.2).
/// Each list lives in its own feature (so the feature's list refresh can
/// drop the cache) and is kept for `catalogCacheFor` (2 min).
/// If the user may not read a list the backend answers 403: the picker shows
/// the error text and the rest of the form still works.
library;

export 'package:pos/modules/salon/features/products/presentation/products_providers.dart'
    show sellableProductsProvider;
export 'package:pos/modules/salon/features/services/presentation/services_providers.dart'
    show activeServicesProvider;
export 'package:pos/modules/salon/features/staff/presentation/staff_providers.dart'
    show activeStaffProvider;

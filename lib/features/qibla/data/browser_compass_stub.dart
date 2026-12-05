import 'heading_service.dart';

/// Version mobile : la boussole passe par le canal natif (heading_service).
bool compassNeedsPermission() => false;

Future<String> requestCompassPermission() => Future.value('granted');

Stream<CompassReading> browserHeadings() =>
    Stream.error(const CompassUnavailableException());

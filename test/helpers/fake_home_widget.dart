import 'package:heures_de_priere/features/home_widget/data/home_widget_gateway.dart';

/// Widget factice : garde les dernières données publiées.
class FakeHomeWidget implements HomeWidgetGateway {
  Map<String, Object?>? snapshot;
  List<DateTime> updateTimes = const [];
  int clearCount = 0;

  @override
  Future<void> publish(
    Map<String, Object?> snapshot,
    List<DateTime> updateTimes,
  ) async {
    this.snapshot = snapshot;
    this.updateTimes = updateTimes;
  }

  @override
  Future<void> clear() async {
    clearCount++;
    snapshot = null;
  }
}

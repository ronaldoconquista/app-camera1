/// Camada de eventos. Hoje devolve dados de exemplo; troque por:
///  - ONVIF PullPoint (tt:RuleEngine/CellMotionDetector) ou
///  - webhook/MQTT do seu NVR / Frigate / MediaMTX.
class CamEvent {
  CamEvent(this.camera, this.type, this.time);
  final String camera, type; // type: 'Humano' | 'Movimento'
  final DateTime time;
}

class EventsRepo {
  static List<CamEvent> recent({String? camera}) {
    final now = DateTime.now();
    final all = [
      CamEvent('Porta da frente', 'Humano', now.subtract(const Duration(minutes: 11))),
      CamEvent('Porta da frente', 'Humano', now.subtract(const Duration(minutes: 12))),
      CamEvent('Porta da frente', 'Movimento', now.subtract(const Duration(minutes: 20))),
    ];
    return camera == null ? all : all.where((e) => e.camera == camera).toList();
  }
}

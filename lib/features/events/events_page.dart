import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/events_repo.dart';

class EventsPage extends StatelessWidget {
  const EventsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final ev = EventsRepo.recent();
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Eventos', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      for (final e in ev)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            child: Row(children: [
              const CircleAvatar(backgroundColor: kOnline, child: Icon(Icons.directions_run, color: Colors.white)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${e.type} detectado', style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('${e.camera} • ${e.time.hour.toString().padLeft(2, '0')}:${e.time.minute.toString().padLeft(2, '0')}'),
              ])),
            ]),
          ),
        ),
    ]);
  }
}

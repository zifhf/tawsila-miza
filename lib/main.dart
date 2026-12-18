import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String supabaseUrl = 'https://cpytxxxjalggdgmgxykv.supabase.co';
const String supabasePublishableKey =
    'sb_publishable_61q3e2Vt5RD5c27jPh66Xw_D2jrvC5R';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabasePublishableKey,
  );
  runApp(const TawsilaMizaApp());
}

class TawsilaMizaApp extends StatelessWidget {
  const TawsilaMizaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'توصيلة ميزه (TM)',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0F766E),
        useMaterial3: true,
      ),
      home: const TripsScreen(),
    );
  }
}

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('توصيلة ميزه (TM)')),
        body: StreamBuilder<List>>(
          stream: supabase
              .from('trips')
              .stream(primaryKey: ['id'])
              .order('departure_at'),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('تعذر تحميل الرحلات: ${snapshot.error}'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final trips = snapshot.data!;
            if (trips.isEmpty) {
              return const Center(child: Text('لا توجد رحلات متاحة حالياً'));
            }
            return ListView.builder(
              itemCount: trips.length,
              itemBuilder: (context, i) {
                final t = trips[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: const Icon(Icons.directions_bus),
                    title: Text(t['route_name']?.toString() ?? 'رحلة'),
                    subtitle: Text('الأجرة: ${t['fare'] ?? ''} ج.م'),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

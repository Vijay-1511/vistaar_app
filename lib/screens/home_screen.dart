import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vistaar_app/providers/weather_provider.dart';
import 'package:vistaar_app/widgets/custom_app_bar.dart';
import 'package:vistaar_app/widgets/weather_card.dart';
import '../providers/auth_provider.dart';
import '../providers/crop_provider.dart';
import 'add_crop_screen.dart';
import '../widgets/bottom_nav_bar.dart';

class HomeScreen extends ConsumerWidget {
  static const routeName = '/home';
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final profile = ref.watch(authProvider).profile ?? {};
    final cropsAsync = ref.watch(userCropsStreamProvider);
    final weatherAsync = ref.watch(weatherProvider);

    return Scaffold(
      appBar: customAppBar(
       'Maha Krishi',
        actions: [
         IconButton(
           icon: const Icon(Icons.logout, color: Color.fromARGB(255, 26, 25, 25)),
            onPressed: () async {
              await ref.read(authProvider.notifier).signOut();
              Navigator.pushReplacementNamed(context, '/login');
             },
          ),
       ],
      ),

      bottomNavigationBar: const BottomNavBar(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, AddCropScreen.routeName),
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [

            //weather card
            weatherAsync.when(
              data: (weather) => WeatherCard(weather: weather),
              loading: () => const Padding(
                padding: EdgeInsets.all(8.0),
                child: CircularProgressIndicator(),
              ),
              error: (e, _) => const Text(
                'Weather unavailable',
                style: TextStyle(color: Colors.red),
              ),
            ),

            const SizedBox(height: 8),

            //user info
            ListTile(
              leading: const Icon(Icons.person),
              title: Text(profile['name'] ?? 'Your name'),
              subtitle: Text(user?.phoneNumber ?? ''),
            ),

            const SizedBox(height: 8),

            //crops heading
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Your Crops',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 8),

            //list of crops
            Expanded(
              child: cropsAsync.when(
                data: (crops) {
                  if (crops.isEmpty) {
                    return const Center(
                      child: Text('No crops yet. Tap + to add.'),
                    );
                  }

                  return ListView.builder(
                    itemCount: crops.length,
                    itemBuilder: (ctx, i) {
                      final crop = crops[i];

                      return Card(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: Colors.green.shade400, // 💚 Green shade border
                            width: 2,
                          ),
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          title: Text(
                            crop['name'] ?? '',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            'Type: ${crop['type'] ?? '-'} • Season: ${crop['season'] ?? '-'}',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              ref
                                  .read(cropProvider.notifier)
                                  .deleteCrop(crop['id'])
                                  .then(
                                (_) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Crop deleted'),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, st) => Center(
                  child: Text('Error loading crops: $e'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


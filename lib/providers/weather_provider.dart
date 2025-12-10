import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import 'location_provider.dart';

final weatherServiceProvider = Provider((ref) => WeatherService());

final weatherProvider = FutureProvider<WeatherModel>((ref) async {
  final position = await ref.watch(locationProvider.future);
  final service = ref.watch(weatherServiceProvider);

  return service.fetchWeather(
    position.latitude,
    position.longitude,
  );
});

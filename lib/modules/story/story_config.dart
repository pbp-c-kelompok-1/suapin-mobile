import '../../core/config/api_config.dart';

class StoryConfig {
  static String get baseUrl => ApiConfig.baseUrl;

  static String api(String path) => '$baseUrl/story/api/$path';
}

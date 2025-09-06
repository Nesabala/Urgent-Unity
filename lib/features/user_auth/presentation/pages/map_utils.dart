import 'package:url_launcher/url_launcher.dart';

class MapUtils {
  MapUtils._(); // Private constructor to prevent instantiation

  static Future<void> openMap(double latitude, double longitude) async {
    final Uri googleMapUri = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$latitude,$longitude",
    );

    if (await canLaunchUrl(googleMapUri)) {
      await launchUrl(googleMapUri);
    } else {
      throw 'Could not open the Map';
    }
  }
}

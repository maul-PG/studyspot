import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/spot_model.dart';

class ShareService {
  static String formatSpotShareText(SpotModel spot) {
    return '''[StudySpot] Rekomendasi Tempat Nugas:
*${spot.name}* (${spot.category})
Alamat: ${spot.address}
Kecepatan Wi-Fi: ${spot.wifiSpeed}
Stopkontak: ${spot.powerOutlets}
Status Keramaian: ${spot.crowdStatus}
Rating: ${spot.rating} (${spot.reviewCount} ulasan)

Buka di Google Maps:
https://maps.google.com/?q=${spot.latitude},${spot.longitude}

Dibagikan via StudySpot Mobile''';
  }

  static Future<void> copyToClipboard(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
  }

  static Future<void> shareSpot(SpotModel spot) async {
    final text = formatSpotShareText(spot);
    await Share.share(text, subject: 'Rekomendasi Tempat Nugas - ${spot.name}');
  }

  static Future<void> openGoogleMaps(double lat, double lng) async {
    final Uri url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }
}

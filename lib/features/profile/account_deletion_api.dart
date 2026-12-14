import 'package:http/http.dart' as http;

import '../../config/constants.dart';

/// Asks the server to delete the account that [idToken] belongs to.
/// Throws when the server answers with anything but 200.
Future<void> requestAccountDeletion(
  String idToken, {
  http.Client? client,
}) async {
  final uri = Uri.parse('${AppConstants.backendBaseUrl}/deleteAccount');
  final headers = {'Authorization': 'Bearer $idToken'};
  final response = client == null
      ? await http.post(uri, headers: headers)
      : await client.post(uri, headers: headers);
  if (response.statusCode != 200) {
    throw http.ClientException('HTTP ${response.statusCode}', uri);
  }
}

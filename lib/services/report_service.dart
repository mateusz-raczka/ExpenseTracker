import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_application/constants/constants.dart';
import 'package:flutter_application/models/responses/chart_data_response.dart';
import 'package:flutter_application/services/auth_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

class ReportService {
  final AuthService _authService = AuthService();

  Future<void> downloadChartReport(ChartDataResponse chartData) async {
    try {
      final response = await _authService.authenticatedPostRequest(
        ApiUrls.chartReportGenerateUrl,
        body: chartData,
      );

      print('Report response: ${response.statusCode}, bytes: ${response.bodyBytes.length}');

      if (response.statusCode == 200) {
        Uint8List bytes = response.bodyBytes;

        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/Raport_${DateTime.now().millisecondsSinceEpoch}.xlsx');
        await file.writeAsBytes(response.bodyBytes, flush: true); 

        await OpenFile.open(file.path, type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
      } else {
        throw Exception('Failed to download report: ${response.statusCode}');
      }
    } catch (e) {
      print('Error downloading report: $e');
    }
  }
}

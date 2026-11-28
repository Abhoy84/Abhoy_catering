import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

class PdfService {
  static Future<void> generateAndDownloadReceipt({
    required String bookingId,
    required String customerName,
    required String customerEmail,
    required String customerPhone,
    required String eventType,
    required DateTime eventDate,
    required String mealCategory,
    required String venueAddress,
    required String pincode,
    required int guestCount,
    required Map<String, int> selectedMenuItems,
    Map<String, String>? itemTranslations,
  }) async {
    final pdf = pw.Document();

    final dateFormatted = DateFormat('dd MMMM, yyyy').format(eventDate);
    final nowFormatted = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());

    // Load a font that supports Bengali characters (Hind Siliguri from Google Fonts)
    pw.Font? bengaliFont;
    try {
      final fontResponse = await http.get(Uri.parse(
          'https://raw.githubusercontent.com/google/fonts/main/ofl/hindsiliguri/HindSiliguri-Regular.ttf'));
      if (fontResponse.statusCode == 200) {
        bengaliFont = pw.Font.ttf(fontResponse.bodyBytes.buffer.asByteData());
      }
    } catch (e) {
      debugPrint('Failed to load Bengali font: $e');
    }

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header with Brand
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'ABHOY CATERING',
                        style: pw.TextStyle(
                          fontSize: 26,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColor.fromHex('#E65100'), // primaryOrange equivalent
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text('Premium Professional Catering Services', style: pw.TextStyle(color: PdfColors.grey700, fontSize: 10)),
                      pw.SizedBox(height: 8),
                      pw.Text('Mangalpur, Ramnagar, Purba Medinipur', style: pw.TextStyle(fontSize: 9)),
                      pw.Text('Phone: +91 8967613858 | +91 7364814984', style: pw.TextStyle(fontSize: 9)),
                      pw.Text('Email: abhaycatering73@gmail.com', style: pw.TextStyle(fontSize: 9)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: pw.BoxDecoration(
                          color: PdfColor.fromHex('#E65100'),
                          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                        ),
                        child: pw.Text('BOOKING RECEIPT', style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text('ID: #DC-$bookingId', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text('Date: $nowFormatted', style: pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                ],
              ),
              
              pw.SizedBox(height: 30),
              pw.Divider(color: PdfColors.grey300),
              pw.SizedBox(height: 20),

              // Summary Sections
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Customer Information
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('CUSTOMER INFORMATION', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.grey800)),
                        pw.SizedBox(height: 10),
                        _buildInfoRow('Name:', customerName),
                        _buildInfoRow('Phone:', customerPhone),
                        _buildInfoRow('Email:', customerEmail),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 40),
                  // Event Summary
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('EVENT SUMMARY', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.grey800)),
                        pw.SizedBox(height: 10),
                        _buildInfoRow('Event Type:', eventType),
                        _buildInfoRow('Date:', dateFormatted),
                        _buildInfoRow('Time:', mealCategory),
                        _buildInfoRow('Guest Count:', guestCount.toString()),
                      ],
                    ),
                  ),
                ],
              ),

              pw.SizedBox(height: 30),
              
              // Venue Section
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('VENUE DETAILS', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 6),
                    pw.Text('$venueAddress, Pincode: $pincode', style: pw.TextStyle(fontSize: 11)),
                  ],
                ),
              ),

              pw.SizedBox(height: 40),
              
              // Menu Items Table
              pw.Text('SELECTED MENU REQUIREMENTS', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 15),

              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(10), child: pw.Text('Item Name', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11))),
                      pw.Padding(padding: const pw.EdgeInsets.all(10), child: pw.Text('Note', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11))),
                    ],
                  ),
                  ...selectedMenuItems.entries.map((entry) {
                    final nameEn = entry.key;
                    final nameBn = itemTranslations?[nameEn] ?? '';
                    final displayName = nameBn.isNotEmpty ? '$nameEn ($nameBn)' : nameEn;

                    return pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            displayName,
                            style: pw.TextStyle(
                              fontSize: 10,
                              font: bengaliFont, // Use the Bengali-capable font here
                            ),
                          ),
                        ),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Custom preference available', style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700))),
                      ],
                    );
                  }),
                ],
              ),

              pw.Spacer(),
              
              // Footer
              pw.Divider(color: PdfColors.grey300),
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Text(
                  'Note: This document serves as a formal requirement summary. Our team will contact you within 24 hours to confirm the final menu, dish selections, and advance payment details.',
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(fontSize: 9, fontStyle: pw.FontStyle.italic, color: PdfColors.grey600),
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  pw.Text('Thank you for choosing Abhoy Catering!', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                ],
              ),
              pw.SizedBox(height: 10),
            ],
          );
        },
      ),
    );

    // Save/Print the PDF
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Abhoy_Catering_Receipt_$bookingId.pdf',
    );
  }

  static pw.Widget _buildInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Row(
        children: [
          pw.Text(label, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
          pw.SizedBox(width: 8),
          pw.Text(value, style: const pw.TextStyle(fontSize: 10)),
        ],
      ),
    );
  }
}

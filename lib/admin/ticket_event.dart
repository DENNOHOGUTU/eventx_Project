import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eventx/services/database.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class TicketEvent extends StatefulWidget {
  const TicketEvent({super.key});

  @override
  State<TicketEvent> createState() => _TicketEventState();
}

class _TicketEventState extends State<TicketEvent> {
  Stream<QuerySnapshot>? ticketStream;
  String? currentUserId;
  List<DocumentSnapshot> filteredDocs = [];
  TextEditingController searchController = TextEditingController();

  Future<void> ontheload() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    currentUserId = prefs.getString("userId");
    ticketStream = await DatabaseMethods().getTickets();
    setState(() {});
  }

  @override
  void initState() {
    ontheload();
    super.initState();
  }

  Future<void> generatePdf(DocumentSnapshot ticket) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build:
            (pw.Context context) => pw.Center(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    "Event: ${ticket['Event']}",
                    style: pw.TextStyle(fontSize: 20),
                  ),
                  pw.Text(
                    "Location: ${ticket['Location']}",
                    style: pw.TextStyle(fontSize: 16),
                  ),
                  pw.Text(
                    "Date: ${ticket['Date']}",
                    style: pw.TextStyle(fontSize: 16),
                  ),
                  pw.Text(
                    "Name: ${ticket['Name']}",
                    style: pw.TextStyle(fontSize: 16),
                  ),
                  pw.Text(
                    "Tickets: ${ticket['Number']}",
                    style: pw.TextStyle(fontSize: 16),
                  ),
                  pw.Text(
                    "Total: \$${ticket['Total']}",
                    style: pw.TextStyle(fontSize: 16),
                  ),
                  pw.SizedBox(height: 20),
                  pw.Text("Ticket ID: ${ticket.id}"),
                ],
              ),
            ),
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File("${output.path}/ticket_${ticket.id}.pdf");
    await file.writeAsBytes(await pdf.save());

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("PDF saved at: ${file.path}")));
  }

  Widget allTicketss() {
    return StreamBuilder<QuerySnapshot>(
      stream: ticketStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs =
            snapshot.data!.docs
                .where(
                  (doc) =>
                      doc["UserId"] == currentUserId &&
                      (searchController.text.isEmpty ||
                          doc["Event"].toString().toLowerCase().contains(
                            searchController.text.toLowerCase(),
                          )),
                )
                .toList();

        if (docs.isEmpty) {
          return const Center(
            child: Text(
              "You haven’t booked any tickets yet!",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          itemCount: docs.length,
          itemBuilder: (context, index) {
            DocumentSnapshot ds = docs[index];

            return Container(
              margin: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 10.0,
              ),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xff6351ec), Colors.blueAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ds["Event"],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6.0),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 6.0),
                                Text(
                                  ds["Location"],
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6.0),
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 6.0),
                                Text(
                                  ds["Date"],
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          ds["EventImage"],
                          height: 80,
                          width: 80,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10.0),
                  Row(
                    children: [
                      const Icon(Icons.person, color: Colors.white),
                      const SizedBox(width: 5.0),
                      Text(
                        ds["Name"],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(width: 10.0),
                      const Icon(Icons.group, color: Colors.white),
                      const SizedBox(width: 5.0),
                      Text(
                        "x${ds["Number"]}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(width: 10.0),
                      const Icon(Icons.attach_money, color: Colors.white),
                      Text(
                        ds["Total"],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10.0),
                  Center(
                    child: QrImageView(
                      data: ds.id,
                      size: 100.0,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => generatePdf(ds),
                    icon: Icon(Icons.picture_as_pdf, color: Colors.white),
                    label: Text(
                      "Download Ticket PDF",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 10,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios_new_outlined,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 20.0),
                  const Text(
                    "My Tickets",
                    style: TextStyle(
                      color: Color(0xff6351ec),
                      fontSize: 24.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: "Search by event name...",
                  prefixIcon: Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (val) => setState(() {}),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(child: allTicketss()),
          ],
        ),
      ),
    );
  }
}

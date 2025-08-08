// 📁 lib/pages/detail_page.dart

/*import 'package:cloud_functions/cloud_functions.dart'; // Keep for M-Pesa
import 'package:eventx/services/database.dart';
import 'package:eventx/services/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:glass_kit/glass_kit.dart'; // For the cool back button

class DetailPage extends StatefulWidget {
  final String image, name, location, date, detail, price;

  const DetailPage({
    super.key,
    required this.date,
    required this.detail,
    required this.image,
    required this.location,
    required this.name,
    required this.price,
    required String time,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  int ticket = 1;
  int total = 0;
  String? name, image, id;
  bool _isPaying = false;

  @override
  void initState() {
    super.initState();
    total = int.tryParse(widget.price) ?? 0;
    ontheload();
  }

  Future<void> ontheload() async {
    name = await SharedPreferenceHelper().getUserName();
    image = await SharedPreferenceHelper().getUserImage();
    id = await SharedPreferenceHelper().getUserId();
    if (mounted) setState(() {});
  }

  Future<void> _handleMpesaPayment() async {
    setState(() => _isPaying = true);
    try {
      String phoneNumber = '2547XXXXXXXX'; // Replace for testing
      if (phoneNumber == '2547XXXXXXXX') {
        throw Exception(
          "Please update the phone number in the code for testing.",
        );
      }

      final callable = FirebaseFunctions.instanceFor(
        region: 'us-central1',
      ).httpsCallable('initiateMpesaPayment');

      final response = await callable.call<Map<String, dynamic>>({
        'phoneNumber': phoneNumber,
        'amount': total.toString(),
      });

      if (response.data['success'] == true) {
        if (mounted) {
          showDialog(
            context: context,
            builder:
                (_) => const AlertDialog(
                  title: Text("M-Pesa Push Sent"),
                  content: Text("Check your phone to complete payment."),
                ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder:
              (_) => AlertDialog(
                title: const Text("Payment Error"),
                content: Text(e.toString()),
              ),
        );
      }
    } finally {
      if (mounted) setState(() => _isPaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Image.asset(
                  widget.image,
                  height: MediaQuery.of(context).size.height * 0.5,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                Container(
                  height: MediaQuery.of(context).size.height * 0.5,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.transparent, Colors.black54],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
                Positioned(
                  top: MediaQuery.of(context).padding.top + 16,
                  left: 16,
                  child: _buildCoolBackButton(),
                ),
                Positioned(
                  bottom: 20,
                  left: 20,
                  right: 20,
                  child: _buildEventHeader(),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "About Event",
                    style: TextStyle(
                      fontSize: 22.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.detail,
                    style: const TextStyle(
                      fontSize: 16.0,
                      color: Colors.black54,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildTicketCounter(),
                  const SizedBox(height: 24),
                  _buildPaymentSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoolBackButton() {
    return GlassContainer.frostedGlass(
      height: 50,
      width: 50,
      shape: BoxShape.circle,
      borderColor: Colors.white.withOpacity(0.3),
      borderWidth: 1.5,
      child: InkWell(
        onTap: () => Navigator.pop(context),
        borderRadius: BorderRadius.circular(25),
        child: const Center(
          child: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildEventHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28.0,
            fontWeight: FontWeight.bold,
            shadows: [Shadow(blurRadius: 10)],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.calendar_month, color: Colors.white70, size: 18),
            const SizedBox(width: 8.0),
            Text(
              widget.date,
              style: const TextStyle(color: Colors.white70, fontSize: 16.0),
            ),
            const SizedBox(width: 20.0),
            const Icon(
              Icons.location_on_outlined,
              color: Colors.white70,
              size: 18,
            ),
            const SizedBox(width: 8.0),
            Text(
              widget.location,
              style: const TextStyle(color: Colors.white70, fontSize: 16.0),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTicketCounter() {
    return Row(
      children: [
        const Text(
          "Number of Tickets",
          style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300, width: 1.5),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: () {
                  if (ticket > 1) {
                    setState(() {
                      ticket -= 1;
                      total -= int.parse(widget.price);
                    });
                  }
                },
                icon: const Icon(Icons.remove, color: Colors.black54),
              ),
              Text(
                ticket.toString(),
                style: const TextStyle(
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    ticket += 1;
                    total += int.parse(widget.price);
                  });
                },
                icon: const Icon(Icons.add, color: Color(0xff6351ec)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentSection() {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Total Amount",
              style: TextStyle(color: Colors.black54, fontSize: 14),
            ),
            Text(
              "KES $total",
              style: const TextStyle(
                color: Color(0xff6351ec),
                fontSize: 24.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const Spacer(),
        ElevatedButton(
          onPressed: _isPaying ? null : _handleMpesaPayment,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xff6351ec),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child:
              _isPaying
                  ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                  : const Text("Pay Now", style: TextStyle(fontSize: 16)),
        ),
      ],
    );
  }
}



*/
// 📁 lib/pages/detail_page.dart

import 'dart:ui'; // Needed for the BackdropFilter (frosted glass effect)
import 'package:animate_do/animate_do.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:eventx/services/database.dart';
import 'package:eventx/services/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DetailPage extends StatefulWidget {
  final String image, name, location, date, detail, price;

  const DetailPage({
    super.key,
    required this.date,
    required this.detail,
    required this.image,
    required this.location,
    required this.name,
    required this.price,
    required String time,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  int ticket = 1;
  int total = 0;
  String? name, image, id;
  bool _isPaying = false;
  final TextEditingController _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    total = int.tryParse(widget.price) ?? 0;
    ontheload();
  }

  Future<void> ontheload() async {
    name = await SharedPreferenceHelper().getUserName();
    image = await SharedPreferenceHelper().getUserImage();
    id = await SharedPreferenceHelper().getUserId();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _showMpesaDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Enter M-Pesa Number"),
        content: Form(
          key: _formKey,
          child: TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            autofocus: true,
            decoration: const InputDecoration(
              prefixText: "254 ",
              labelText: "Phone Number",
              hintText: "712345678",
              border: OutlineInputBorder(),
            ),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(9),
            ],
            validator: (value) {
              if (value == null || value.isEmpty)
                return 'Please enter your phone number';
              if (value.length != 9) return 'Number must be 9 digits';
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          ElevatedButton(
              onPressed: _handleMpesaPayment, child: const Text("Pay")),
        ],
      ),
    );
  }

  Future<void> _handleMpesaPayment() async {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(context);
    setState(() => _isPaying = true);

    try {
      final phoneNumber = "254${_phoneController.text.trim()}";

      final HttpsCallable callable =
          FirebaseFunctions.instanceFor(region: 'us-central1')
              .httpsCallable('initiateMpesaPayment');

      final response = await callable.call<Map<String, dynamic>>({
        'phoneNumber': phoneNumber,
        'amount': total.toString(),
      });

      if (response.data['success'] == true) {
        Map<String, dynamic> bookingDetail = {
          "Number": ticket.toString(),
          "Total": total.toString(),
          "Event": widget.name,
          "Location": widget.location,
          "Date": widget.date,
          "Name": name,
          "Image": image,
          "EventImage": widget.image,
          "Status": "pending_confirmation"
        };
        await DatabaseMethods().addUserBooking(bookingDetail, id!);
        await DatabaseMethods().addAdminTickets(bookingDetail);

        if (mounted) {
          showDialog(
            context: context,
            builder: (_) => const AlertDialog(
              title: Text("Request Sent"),
              content: Text(
                  "Check your phone and enter your M-Pesa PIN to complete payment."),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Payment Error"),
            content: Text(e.toString()),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isPaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false, // Allow image to go to the top edge of the screen
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.only(bottom: 24), // Add padding at the bottom
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- SECTION 1: Header Image and Overlay ---
              // This is your original layout structure
              Stack(
                children: [
                  Image.asset(
                    widget.image.isNotEmpty
                        ? widget.image
                        : "images/placeholder.jpg",
                    height: MediaQuery.of(context).size.height * 0.5,
                    width: MediaQuery.of(context).size.width,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    height: MediaQuery.of(context).size.height * 0.5,
                    width: MediaQuery.of(context).size.width,
                    // The Column for the back button and details overlay
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment
                          .start, // Align back button to the left
                      children: [
                        // The Cool Back Button
                        Padding(
                          padding: EdgeInsets.only(
                            top: MediaQuery.of(context).padding.top + 16,
                            left: 16,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(25),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                              child: Container(
                                height: 50,
                                width: 50,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.white.withOpacity(0.3)),
                                ),
                                child: IconButton(
                                  icon: const Icon(
                                      Icons.arrow_back_ios_new_rounded,
                                      color: Colors.white),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // The Event Details Overlay
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20.0, vertical: 16.0),
                          width: MediaQuery.of(context).size.width,
                          color: Colors
                              .black54, // A slightly darker overlay for better contrast
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(widget.name,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 28.0,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.calendar_month,
                                      color: Colors.white70, size: 18),
                                  const SizedBox(width: 8.0),
                                  Text(widget.date,
                                      style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 16.0)),
                                  const SizedBox(width: 20.0),
                                  const Icon(Icons.location_on_outlined,
                                      color: Colors.white70, size: 18),
                                  const SizedBox(width: 8.0),
                                  Expanded(
                                      child: Text(widget.location,
                                          style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 16.0),
                                          overflow: TextOverflow.ellipsis)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // --- SECTION 2: Body Content (with polished UI) ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeInUp(
                        child: const Text("About Event",
                            style: TextStyle(
                                fontSize: 22.0, fontWeight: FontWeight.bold))),
                    const SizedBox(height: 8),
                    FadeInUp(
                        delay: const Duration(milliseconds: 100),
                        child: Text(widget.detail,
                            style: const TextStyle(
                                fontSize: 16.0,
                                color: Colors.black54,
                                height: 1.5))),
                    const SizedBox(height: 24),
                    FadeInUp(
                        delay: const Duration(milliseconds: 200),
                        child: _buildTicketCounter()),
                    const SizedBox(height: 30),
                    FadeInUp(
                        delay: const Duration(milliseconds: 300),
                        child: _buildPaymentSection()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET BUILDERS for the polished UI ---

  Widget _buildTicketCounter() {
    return Row(
      children: [
        const Text("Number of Tickets",
            style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold)),
        const Spacer(),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300, width: 1.5),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              IconButton(
                  onPressed: () {
                    if (ticket > 1) {
                      setState(() {
                        ticket -= 1;
                        total -= int.tryParse(widget.price) ?? 0;
                      });
                    }
                  },
                  icon: const Icon(Icons.remove, color: Colors.black54)),
              Text(ticket.toString(),
                  style: const TextStyle(
                      fontSize: 20.0, fontWeight: FontWeight.bold)),
              IconButton(
                  onPressed: () {
                    setState(() {
                      ticket += 1;
                      total += int.tryParse(widget.price) ?? 0;
                    });
                  },
                  icon: const Icon(Icons.add, color: Color(0xff6351ec))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentSection() {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Total Amount",
                style: TextStyle(color: Colors.black54, fontSize: 14)),
            Text("KES $total",
                style: const TextStyle(
                    color: Color(0xff6351ec),
                    fontSize: 24.0,
                    fontWeight: FontWeight.bold)),
          ],
        ),
        const Spacer(),
        ElevatedButton(
          onPressed: _isPaying ? null : _showMpesaDialog,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xff6351ec),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: _isPaying
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2))
              : const Text("Pay with M-Pesa", style: TextStyle(fontSize: 16)),
        ),
      ],
    );
  }
}

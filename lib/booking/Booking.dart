import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // مكتبة قاعدة البيانات
import 'package:firebase_auth/firebase_auth.dart';     // مكتبة التحقق من المستخدم

class BookingPage extends StatefulWidget {
  final String bookingType;

  const BookingPage({super.key, required this.bookingType});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  DateTime? _selectedDate;
  String? _selectedLocation;
  String? _selectedTimeSlot;
  bool _isLoading = false;

  final List<String> _availableSlots = [
    '8:00 AM', '9:00 AM', '10:00 AM', '11:00 AM',
    '12:00 PM', '1:00 PM', '2:00 PM', '3:00 PM',
  ];
  
  final List<String> _locations = [
    'Marka DVLD Center (Main Office)',
    'Amman - Sweileh Licensing Center',
    'Amman - Abu Nuseir Licensing Center',
    'Amman - Jabal Al-Hussein / Downtown Licensing Center',
    'Zarqa Licensing Center',
    'Irbid Licensing Center',
    'Aqaba Licensing Center',
    'Madaba Licensing Center',
    'Salt Licensing Center',
    'Karak Licensing Center',
    'Mafraq Licensing Center',
    'Jerash Licensing Center',
    'Ajloun Licensing Center',
  ];
  
  late final List<DateTime> _availableDates;

  @override
  void initState() {
    super.initState();
    _availableDates = _generateAvailableWorkingDays(30);
  }

  List<DateTime> _generateAvailableWorkingDays(int count) {
    List<DateTime> dates = [];
    DateTime currentDate = DateTime.now();
    while (dates.length < count) {
      currentDate = currentDate.add(const Duration(days: 1));
      if (currentDate.weekday != DateTime.friday &&
          currentDate.weekday != DateTime.saturday) {
        dates.add(currentDate);
      }
    }
    return dates;
  }

  Future<void> _saveBookingToFirestore() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text('Error: No user logged in!')),
        );
        setState(() => _isLoading = false);
        return;
      }

      final QuerySnapshot existingBookings = await FirebaseFirestore.instance
          .collection('bookings')
          .where('userId', isEqualTo: user.uid)
          .where('bookingType', isEqualTo: widget.bookingType)
          .get();

      if (existingBookings.docs.isNotEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('You already have a booked session for ${widget.bookingType}!'),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 4),
          ),
        );
        setState(() => _isLoading = false);
        return; 
      }

      await FirebaseFirestore.instance.collection('bookings').add({
        'userId': user.uid,                
        'bookingType': widget.bookingType, 
        'location': _selectedLocation,     
        'date': _selectedDate,            
        'timeSlot': _selectedTimeSlot,    
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'Confirmed',            
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Booking Confirmed!\n${widget.bookingType} at $_selectedLocation',
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );

      Navigator.pushReplacementNamed(context, 'home');

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to book: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.bookingType} Booking',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color.fromARGB(255, 25, 49, 85),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _buildBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('1. Select Location'),
              _buildLocationDropdown(),
              const SizedBox(height: 30),

              _buildSectionTitle('2. Select Date (30 Working Days)'),
              _buildCalendarPicker(),
              const SizedBox(height: 30),

              if (_selectedDate != null && _selectedLocation != null) ...[
                _buildSectionTitle('3. Select Time Slot'),
                _buildTimeSlotSelector(),
                const SizedBox(height: 40),
              ],

              _buildBookingButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildLocationDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonFormField<String>(
        isExpanded: true,
        decoration: const InputDecoration(border: InputBorder.none, hintText: 'Choose a Test Center'),
        value: _selectedLocation,
        items: _locations.map((String location) {
          return DropdownMenuItem<String>(
            value: location,
            child: Text(location, overflow: TextOverflow.ellipsis, maxLines: 1),
          );
        }).toList(),
        onChanged: (newValue) {
          setState(() {
            _selectedLocation = newValue;
            _selectedDate = null;
            _selectedTimeSlot = null;
          });
        },
      ),
    );
  }

  Widget _buildCalendarPicker() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              _selectedDate == null
                  ? 'Select a date'
                  : 'Selected Date: ${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          const Divider(),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _availableDates.length,
              itemBuilder: (context, index) {
                final date = _availableDates[index];
                final isSelected = date.isAtSameMomentAs(_selectedDate ?? DateTime(0));
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedDate = date;
                        _selectedTimeSlot = null;
                      });
                    },
                    child: Container(
                      width: 60,
                      decoration: BoxDecoration(
                        color: isSelected ? const Color.fromARGB(255, 25, 49, 85) : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            date.day.toString(),
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          Text(
                            _getDayOfWeek(date.weekday),
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getDayOfWeek(int weekday) {
    switch (weekday) {
      case DateTime.sunday: return 'Sun';
      case DateTime.monday: return 'Mon';
      case DateTime.tuesday: return 'Tue';
      case DateTime.wednesday: return 'Wed';
      case DateTime.thursday: return 'Thu';
      case DateTime.friday: return 'Fri';
      case DateTime.saturday: return 'Sat';
      default: return '';
    }
  }

  Widget _buildTimeSlotSelector() {
    return Wrap(
      spacing: 10.0,
      children: _availableSlots.map((slot) {
        final isSelected = slot == _selectedTimeSlot;
        return ActionChip(
          label: Text(slot),
          backgroundColor: isSelected ? const Color.fromARGB(255, 25, 49, 85) : Colors.grey.shade200,
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w500,
          ),
          onPressed: () {
            setState(() {
              _selectedTimeSlot = slot;
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildBookingButton() {
    final bool canBook = _selectedDate != null &&
        _selectedLocation != null &&
        _selectedTimeSlot != null;

    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: (canBook && !_isLoading)
            ? _saveBookingToFirestore
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color.fromARGB(255, 25, 49, 85),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 4,
          disabledBackgroundColor: Colors.grey.shade600,
        ),
        child: _isLoading
            ? const SizedBox(
                height: 25,
                width: 25,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
              )
            : const Text(
                'Book Now',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  Widget _buildBackground({required Widget child}) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.fromARGB(255, 25, 49, 85),
            Color.fromARGB(255, 129, 134, 146),
            Color.fromARGB(255, 183, 193, 202),
          ],
        ),
      ),
      child: SafeArea(child: child),
    );
  }
}
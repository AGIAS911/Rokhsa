import 'package:flutter/material.dart';
import 'package:my_project_new/booking/Booking.dart';

class HomeComp extends StatelessWidget {
  const HomeComp({super.key});

  static const List<String> titles = [
    "Theory Exam Booking",
    "Practical Exam Booking",
    "License Renewal",
    "Vehicle Registration"
  ];

  static const List<IconData> icons = [
    Icons.library_books,
    Icons.directions_car,
    Icons.credit_card,
    Icons.car_crash,
  ];

  void _navigateToPage(BuildContext context, int index) {
    Widget destinationPage;

    switch (index) {
      case 0:
        destinationPage = const BookingPage(bookingType: 'Theory');
        break;
      case 1:
        destinationPage = const BookingPage(bookingType: 'Practical');
        break;
      case 2:
        destinationPage = const BookingPage(bookingType: 'Renew License');
        break;
        case 3: destinationPage = const BookingPage(bookingType: 'Vehicle Registration');
      default:
        return;
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => destinationPage));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: titles.length,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          return Card(
            elevation:
                2, 
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: Colors.grey.shade300, width: 1),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                // Call the new navigation logic
                _navigateToPage(context, index);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 18,
                  horizontal: 20,
                ),
                child: Row(
                  children: [
                    Icon(
                      icons[index],
                      size: 32,
                      color: const Color(0xFF193155),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Text(
                        titles[index],
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 18,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

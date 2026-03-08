import 'package:app_inventory/pages/special_powers/employee/all_employee.dart';
import 'package:app_inventory/pages/special_powers/machine/machine_manage.dart';
import 'package:app_inventory/pages/special_powers/menu/menu.dart';
import 'package:app_inventory/pages/special_powers/pay/pay_page.dart';
import 'package:app_inventory/pages/special_powers/schedule/schedule_page.dart';
import 'package:app_inventory/pages/special_powers/shift/shift_page.dart';
import 'package:flutter/material.dart';

part 'manage_card.dart';

class Manage extends StatelessWidget {
  const Manage({super.key});

  @override
  Widget build(BuildContext context) {
    
    final List<Map<String, dynamic>> cardData = [
      {
        'title': 'Employee Shifts',
        'route': const ShiftPage(),
        'imageUrl': 'https://trafft.com/wp-content/uploads/2023/07/effective-scheduling-768x439.jpg',
      },
      {
        'title': 'Schedule',
        'route': const SchedulePage(),
        'imageUrl': 'https://blog.zohowebstatic.com/sites/zblogs/images/shifts/shiftscheduleblog/image_in_slide_2_of_different_types_of_schedules_-_know_whats_right_for_you.jpeg',
      },
      {
        'title': 'Employee',
        // 'route': const AddEmployeePage(),
        'route': const EmployeeListPage(),
        'imageUrl': 'https://static.vecteezy.com/system/resources/thumbnails/001/879/530/small/people-approve-new-employee-registration-application-signature-for-a-new-agreement-with-a-good-five-star-rating-illustration-concept-for-landing-page-web-ui-banner-flyer-poster-template-free-vector.jpg',
      },
      {
        'title': 'Pay',
        'route': const PayPage(),
        'imageUrl': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRWUgnECo1Pee93aryxP3F2-K6MUG16TjyeIw&s',
      },
      {
        'title': "Machine",
        // 'route': const MachinePage(),
        'route': const MachineManagementPage(),
        'imageUrl': "https://www.shutterstock.com/image-vector/conveyor-system-manipulators-flat-style-600nw-370508996.jpg",
      },
      {'title': "Edit Menu",
      'route': const MenuPage(),
      'imageUrl': "https://img.freepik.com/free-vector/wok-box-flat-background-composition-with-view-fastfood-combo-menu-items-noodles-sushi-beer-illustration_1284-57109.jpg"
      },
    ];

    return ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: cardData.length,
        itemBuilder: (context, index) {
          return ManageCard(
            title: cardData[index]['title']!,
            page: cardData[index]['route']!,
            imageUrl: cardData[index]['imageUrl']!,
          );
        },
      );
  }
}

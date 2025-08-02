import 'package:curesage/features/main/screens/appointment/appointment_form.dart';
import 'package:curesage/features/main/screens/home/widgets/doctor_carousel.dart';
import 'package:curesage/features/main/screens/home/widgets/headings.dart';
import 'package:curesage/features/main/screens/home/widgets/home_appbar.dart';
import 'package:curesage/features/main/screens/home/widgets/photo_slider.dart';
import 'package:curesage/features/main/screens/home/widgets/search_container.dart';
import 'package:curesage/features/main/screens/home/widgets/service%20_card.dart';
import 'package:curesage/features/main/screens/medical_history/history.dart';
import 'package:curesage/features/main/screens/medication/medications.dart';
import 'package:curesage/utils/constants/image_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../utils/helpers/helper_functions.dart';
import '../../../../data/repositories/main/appointment_repository.dart';
import '../../models/appointment_model.dart';

class HomeScreen extends StatelessWidget implements PreferredSizeWidget{
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final darkMode = CHelperfunctions.isDarkMode(context);

    final TextEditingController searchController = TextEditingController();

    void handleSearch() {
      String query = searchController.text.trim();
      if (query.isNotEmpty) {
        Get.to(() => MHistory(searchQuery: query));
      }
    }

    return Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              HomeAppBar(),
              const SizedBox(height: 8.0),
              SearchContainer(searchController: searchController, onSearch: handleSearch,),
              const SizedBox(height: 32.0),
              DoctorCarousel(),
              const SizedBox(height: 32.0),
              Headings(SectionHeading: "Our services",),
              const SizedBox(height: 32.0),

              SingleChildScrollView(
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Book Appointment Card
                      ServiceCard(
                        icon: Icons.calendar_today,
                        label: 'Book\nappointment',
                        onTap: ()=>Get.to(()=>AppointmentForm()),
                      ),
                      // Medical History Card
                      ServiceCard(
                        icon: Icons.receipt_long,
                        label: 'Medical\nHistory',
                        onTap: ()=>Get.to(()=>MHistory()),

                      ),
                      // Medication Card
                      ServiceCard(
                        icon: Icons.medication,
                        label: 'Medication',
                        onTap: ()=>Get.to(()=>MedicationsScreen()),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32.0),
              Headings(SectionHeading: "Pictures of our clinic",),

              const SizedBox(height: 32.0),

              Padding(padding: EdgeInsets.all(24.0),
                  child: PhotoSlider(banners: [CImages.clin1,CImages.clin2,CImages.clin3,CImages.clin4,],)),
            ],
          ),
        ));
  }

  Future<void> navigateToMedications() async {
    final latestAppointment = await _fetchLatestPastAppointment();
    if (latestAppointment != null) {
      Get.to(() => MedicationsScreen());
    } else {
      Get.snackbar("No Medications", "No past appointments found.");
    }
  }

  Future<AppointmentModel?> _fetchLatestPastAppointment() async {
    final aptRepo = Get.put(AppointmentRepository());
    List<AppointmentModel> appointments = await aptRepo.getUserAppointments();

    DateTime now = DateTime.now();
    appointments.sort((a, b) => b.date.compareTo(a.date));

    return appointments.firstWhereOrNull((appointment) => appointment.date.isBefore(now));
  }

  @override
  // TODO: implement preferredSize
  Size get preferredSize => throw UnimplementedError();
}








import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../utils/constants/image_strings.dart';
import '../../../../../utils/device/device_utility.dart';
import '../doctor_info.dart';

class DoctorCarousel extends StatelessWidget {
  const DoctorCarousel({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        width: CDeviceUtils.getScreenWidth(context) * 0.80,
        height: 200,
        decoration: BoxDecoration(
          color: Color(0xff3677fe),
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8.0),
                  Text(
                    'Dr. Dharmesh Patel',
                    style: Theme
                        .of(context)
                        .textTheme
                        .headlineSmall,
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    'Tap here to know more\nabout Dr. Dharmesh Patel',
                    style: Theme
                        .of(context)
                        .textTheme
                        .bodySmall,
                  ),
                  const SizedBox(height: 16.0),
                  ElevatedButton(
                    onPressed: () =>Get.to(()=> DoctorInfo()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white, // White button background
                      foregroundColor: Color(0xff3677fe),
                      // Set smaller size
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    ),
                    child: Text('Check now'),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomRight: Radius.circular(16.0),
                ),
                child: Image.asset(
                  CImages.doctor,
                  fit: BoxFit.cover, // Scale the image to cover its area
                  width: 165, // Adjusted width
                  height: 165, // Adjusted height
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
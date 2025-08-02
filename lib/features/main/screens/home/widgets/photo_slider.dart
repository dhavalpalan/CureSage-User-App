import 'package:carousel_slider/carousel_slider.dart';
import 'package:curesage/features/main/screens/home/widgets/rounded_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common/widgets/custom_shapes/container/containers.dart';
import '../../../controllers/home/home_controller.dart';

class PhotoSlider extends StatelessWidget {
  const PhotoSlider({
    super.key, required this.banners,
  });

  final List<String> banners;

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());
    return Column(
      children: [
        CarouselSlider(
            options: CarouselOptions(
              viewportFraction: 1,
              onPageChanged: (index, _) => controller.updatePageIndicator(index),
            ),
            items:banners.map((url)=> RoundedImage(imageUrl: url)).toList()
        ),
        const SizedBox(height: 16.0),
        Center(
          child: Obx(
                ()=> Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for(int i=0;i<banners.length;i++) CircularContainer(
                  width: 20,
                  height: 4,
                  margin: const EdgeInsets.only(right: 10),
                  backgroundColor: controller.CarouselCurrentIndex.value == i ? Color(0xff3677fe): Colors.grey,
                )
              ],
            ),
          ),
        )
      ],
    );
  }
}
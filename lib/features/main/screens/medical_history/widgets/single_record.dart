import 'package:curesage/features/main/screens/medical_history/widgets/single_history_details.dart';
import 'package:curesage/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../common/widgets/custom_shapes/container/rounded_container.dart';

class SingleRecord extends StatelessWidget {
  const SingleRecord({super.key, required this.selectedAddress});

  final bool selectedAddress;


  @override
  Widget build(BuildContext context) {
    final darkMode = CHelperfunctions.isDarkMode(context);
    return RoundedContainer(
      onTap: (){},
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      showBorder: true,
      backgroundColor: selectedAddress
          ? Color(0xff3677fe).withValues(alpha: 0.5)
          : Colors.transparent,
      borderColor: selectedAddress
          ? Colors.transparent
          : darkMode
          ? Color(0xFF4f4f4f)
          : Colors.grey,
      margin: EdgeInsets.only(bottom: 16),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Cold",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              const Text("Date: 21/09/2024",
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              const Text("Dolo\nParacetamol\nSofromycil", softWrap: true,)
            ],
          )
        ],
      ),
    );
  }
}

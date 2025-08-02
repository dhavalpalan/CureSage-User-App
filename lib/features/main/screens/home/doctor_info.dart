import 'package:curesage/common/widgets/appbar/appbar.dart';
import 'package:curesage/utils/constants/image_strings.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class DoctorInfo extends StatelessWidget implements PreferredSizeWidget{
  const DoctorInfo({super.key});


  void _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber); // Proper URI format

    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      debugPrint('Could not launch $phoneUri');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

        appBar: CAppBar(
          title: Text("Doctor Information"),
          showBackArrow: true,
        ),

        body: SingleChildScrollView(
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Doctor's profile image and details
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Profile image
                        Container(
                          width: 150,
                          height: 180,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image(
                              image: AssetImage(CImages.doc), // Path to your asset
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        // Doctor's name and specialization
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(left: 8, top: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Dr. Dharmesh Patel",
                                    style: Theme.of(context).textTheme.headlineSmall,
                                    maxLines: 2,
                                    overflow: TextOverflow.visible,
                                  ),
                                  const SizedBox(height:8),
                                  Text(
                                    "BHMS",
                                    style: Theme.of(context).textTheme.bodyMedium!.apply(color: Colors.grey),
                                  ),

                                  SizedBox(height: 54),
                                  // Contact buttons
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: [
                                      IconButton(
                                        onPressed: () async {
                                          const phoneNumber = 'sms:9662394076'; // Replace with actual number
                                          if (await canLaunchUrl(Uri.parse(phoneNumber))) {
                                            await launchUrl(Uri.parse(phoneNumber));
                                          } else {
                                            throw 'Could not launch $phoneNumber';
                                          }
                                        },
                                        icon: Icon(Icons.email),
                                      ),

                                      const SizedBox(width: 32),
                                      IconButton(
                                        onPressed: () => _makePhoneCall('9662394076'), // Ensure correct format
                                        icon: Icon(Icons.phone),
                                      )
                                    ],
                                  ),
                                ],

                              ),
                            ),

                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "About doctor",
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      "Dr. Dharmesh Patel completed his B.H.M.S. from well-know B.J. Medical College Civil-hospital, Ahmedabad in 2006."
                          "DPM and MD- Psychiatry from Sheth K.M. School of Postgraduate , NHL Municipal Medical college, Ahmedabad in 2010.",
                      style: Theme.of(context).textTheme.bodySmall!.apply(color: Colors.grey),
                    ),

                    const SizedBox(height: 32),

                    DocClinicInfo(icon: Icons.location_on, title: 'Address', subtitle: 'Near Raghuvanshi Chokdi \nRavalwadi Relocation site \n Bhuj - Kutch',),

                    const SizedBox(height: 16),

                    DocClinicInfo(icon: Icons.access_time, title: 'Daily Practice', subtitle: 'Monday - Saturday\nOpen till 8 PM'),

                  ],
                ),
              ),
            ])));
  }

  @override
  // TODO: implement preferredSize
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class DocClinicInfo extends StatelessWidget {
  const DocClinicInfo({
    super.key, required this.icon, required this.title, required this.subtitle,
  });

  final IconData icon;
  final String title, subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.grey),
        SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: Theme.of(context).textTheme.headlineSmall
              ),
              SizedBox(height: 4),
              Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall!.apply(color: Colors.grey)
              ),
            ],
          ),
        ),
      ],
    );
  }
}

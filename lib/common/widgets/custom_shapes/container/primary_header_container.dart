import 'package:curesage/common/widgets/custom_shapes/container/containers.dart';
import 'package:curesage/common/widgets/custom_shapes/curved_edges/curved_edges_widget.dart';
import 'package:flutter/material.dart';

class PrimaryHeaderContainer extends StatelessWidget {
  const PrimaryHeaderContainer({super.key,  required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CurvedEdgesWidget(
      child: Container(
        color: Color(0xff3677fe),
        child:Stack(
          children: [
            Positioned(top:-150,right: -250,child: CircularContainer(backgroundColor: Colors.white.withValues(alpha:0.1),)),
            Positioned(top: 100, right: -300, child: CircularContainer(backgroundColor: Colors.white.withValues(alpha:0.1),)),
            child
          ],
        )
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class TopBar extends StatelessWidget
    implements PreferredSizeWidget {

  const TopBar({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    return AppBar(

      titleSpacing: 16,

      title: const Row(

        children: [

          CircleAvatar(
            radius: 20,

            backgroundColor:
            AppColors.userBubble,

            child: Icon(
              Icons.smart_toy,
              color: Colors.white,
            ),
          ),

          SizedBox(width: 12),

          Column(

            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [

              Text(
                "AI Assistant",
              ),

              Text(

                "Online",

                style: TextStyle(
                  fontSize: 12,
                  color:
                  AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize =>
      const Size.fromHeight(kToolbarHeight);
}
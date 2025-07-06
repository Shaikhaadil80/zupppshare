import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zupppshare/aboutus.dart';
import 'package:zupppshare/privacypolicy.dart';

Color appBaseColor = const Color(0xFF0AB39C);



Drawer myDrawer(String title,context) {
  return Drawer(
    child: ListView(
      children: [
        DrawerHeader(
          decoration: BoxDecoration(
            color: Colors.white,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundImage: 
                    // (AllCommonData.userData != null &&
                    //         AllCommonData.userData?.employeeImg != null)
                    //     ? MemoryImage(base64Decode(AllCommonData
                    //         .userData!.employeeImg!
                    //         .split("base64,")
                    //         .last))
                    //     : 
                        AssetImage(
                            "assets/zuppplogo.png",
                          ),
                    minRadius: 50,
                  ),
                ],
              ),
              SizedBox(height: 10), // Spacing between image and text
              Row(
                children: [
                  Text(
                    // AllCommonData.userData?.personalName ??
                        "Zuppp Share", // Display name
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white, // Change color as needed
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        //  const Row(
        //     children: [
        //        CircleAvatar(
        //         backgroundImage: AssetImage(
        //           "assets/lngtruck.jpg",
        //         ),
        //       ),
        //     ],
        //   ),
        listofdrawer(
              'Privacy Policy',
              Icons.privacy_tip,
              onTap: (){
                Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PrivacyPolicyPage(),
                      ));
              }
               ),
               
        listofdrawer(
              'About Us',
              Icons.info_outline,
              onTap: (){
                Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AboutUsPage(
                        ),
                      ));
              }
               ),
      ],
    ),
  );
}

Widget listofdrawer(String name, IconData  ? icon,{ Function()? onTap}) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: (){
              onTap!();},
            child: Card(
              elevation: 5,
              child: SizedBox(
                // height: 50,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal:  8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: icon==null ? Icon(Icons.privacy_tip) : Icon(icon)
                        // Image.asset(
                        //   path,
                        //   // "assets/lngtruck.jpg",
                        //   height: 30,
                        //   // fit: BoxFit.fill,
                        // ),
                      ),
                      Expanded(
                        child: SizedBox(
                          child: Row(
                            children: [
                              Expanded(child: Text(name,textAlign: TextAlign.start,style: TextStyle(fontWeight: FontWeight.bold,color: Colors.blue.shade700 ),)),
                            ],
                          ),),
                      ),
                      
                      
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

void showmsg(BuildContext context, String msg, {bool? result}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg),
      backgroundColor: result ?? false ? Colors.green : Colors.red,
    ),
  );
}

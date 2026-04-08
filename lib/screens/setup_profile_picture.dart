import 'dart:io';

import 'package:chat_app/screens/home_screen.dart';
import 'package:chat_app/services/profile_service.dart';
import 'package:chat_app/widgets/custom_widgets.dart';
import 'package:flutter/material.dart';

class ProfilePicture extends StatefulWidget {
  const ProfilePicture({super.key});

  @override
  State<ProfilePicture> createState() => _ProfilePictureState();
}

class _ProfilePictureState extends State<ProfilePicture> {

  File? selectedImage;

  bottomsheet(){
    showModalBottomSheet(context: context,
        builder: (context) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: Icon(Icons.camera_alt),
                    title: Text('Open Camera'),
                      onTap: () async {
                        final image = await ProfileServices.pickAndUploadFromCamera();

                        if (image != null) {
                          setState(() {
                            selectedImage = image;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('✅ Image uploaded successfully')),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('❌ Upload failed or cancelled')),
                          );
                        }
                        Navigator.pop(context); // Close the bottom sheet
                      }
                  ),
                  Divider(),
                  ListTile(
                    leading: Icon(Icons.browse_gallery),
                    title: Text('Upload from Gallery'),
                      onTap: () async {
                        final image = await ProfileServices.pickAndUploadFromGallery();

                        if (image != null) {
                          setState(() {
                            selectedImage = image;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('✅ Image uploaded successfully')),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('❌ Upload failed or cancelled')),
                          );
                        }
                        Navigator.pop(context); // Close the bottom sheet
                      }
                  )
                ],
              ),
            ),
          );
        });
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Profile Picture',style: TextStyle(color: Color(0xFFE0E0E0)),),
        backgroundColor: Color(0xFF1E1E1E),
        actions: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: InkWell(
              onTap: (){
                Navigator.push(context, MaterialPageRoute(builder: (context) => HomeScreen(),));
              },
              child: Text('Skip',style: TextStyle(
                decoration: TextDecoration.underline,
                color: Color(0xFFBB86FC)
              ),),
            ),
          )
        ],
      ),
      body:
      Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              children: [
            Container(
              padding: EdgeInsets.all(4), // space for glow
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF00E5FF).withOpacity(0.7), // neon cyan glow
                    blurRadius: 10, // how soft the glow is
                    spreadRadius: 1, // how far the glow spreads
                  ),
                ],
              ),
              child: CircleAvatar(
                backgroundColor: Color(0xFF00E5FF),
                radius: 80,
                child: CircleAvatar(
                  backgroundColor: Color(0xFF1E1E1E),
                  radius: 79,
                  backgroundImage: selectedImage!=null? FileImage(selectedImage!):null,
                  child: selectedImage==null?Icon(Icons.person_rounded, size: 130, color: Color(0xFF9E9E9E)):null,
                ),
              ),
            ),
                if(selectedImage==null)
                Positioned(
                    bottom: 0,
                    right: 0,
                    child:
                    InkWell(
                      onTap: (){
                        bottomsheet();
                      },
                      child: Container(
                        width: 40,
                          height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF00E5FF)
                        ),
                        child: Icon(Icons.add,color: Colors.black,),
                      ),
                    )
                )
        ]
    ),
            SizedBox(height: 15,),
            Text(selectedImage!=null ? 'Profile Picture Added' : 'Add Profile Picture',style: TextStyle(fontSize: 21,color: Color(0xFF9E9E9E)),),
            if(selectedImage!=null)
              UiHelper.CustomButton('OK', 40, 200, (){
                Navigator.push(context, MaterialPageRoute(builder: (context) => HomeScreen(),));
              })
          ],
        ),
      ),
    );
  }
}

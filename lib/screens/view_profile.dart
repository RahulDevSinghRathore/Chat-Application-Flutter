import 'dart:io';

import 'package:chat_app/services/profile_service.dart';
import 'package:chat_app/services/user_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ViewProfile extends StatefulWidget {
  const ViewProfile({super.key});

  @override
  State<ViewProfile> createState() => _ViewProfileState();
}

class _ViewProfileState extends State<ViewProfile> {

  Map<String,dynamic>?ProfileData;

TextEditingController usernameController = TextEditingController();

Future<String?> fetchUsername(String userID) async {
  final response = await Supabase.instance.client
  .from('profiles')
  .select('username')
  .eq('id', userID)
  .single();

  return response['username'];
}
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
                          final File? image = await ProfileServices.pickAndUploadFromCamera();

                          if (image != null) {
                            await loadProfile();
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('✅ Profile picture updated'))
                              );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('⚠️ No image selected'))
                            );
                          }
                          Navigator.pop(context);
                        }
                  ),
                  Divider(),
                  ListTile(
                      leading: Icon(Icons.browse_gallery),
                      title: Text('Upload from Gallery'),
                      onTap: () async {
                        final File? image = await ProfileServices.pickAndUploadFromGallery();

                        if (image != null) {
                          await loadProfile();
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('✅ Profile picture updated'))
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('⚠️ No image selected'))
                          );
                        }
                        Navigator.pop(context);// Close the bottom sheet
                      }
                  ),
                  Divider(),
                  ListTile(
                    leading: Icon(Icons.delete),
                    title: Text('Remove Profile Picture'),
                    onTap: () async {
                      Navigator.pop(context); // Close bottom sheet first

                      try {
                        await ProfileServices.removeProfilePicture();
                        await Future.delayed(const Duration(milliseconds: 200));
                        await loadProfile(); // Reload UI
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('✅ Profile Picture removed')),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('⚠️ Error: ${e.toString()}')),
                        );
                      }
                    },

                  ),

                ],
              ),
            ),
          );
        });
  }

  @override
  void initState() {
    super.initState();
    loadProfile();
    fetchAndSetUsername();
  }

  Future<void> fetchAndSetUsername() async {
    final user = Supabase.instance.client.auth.currentUser;
    if(user!=null){
      final username = await fetchUsername(user.id);
      usernameController.text = username ?? '';
    }
  }

  Future<void> loadProfile() async {
    final userID = Supabase.instance.client.auth.currentUser!.id;
    final data = await UserService.getUserbyID(userID);

    if (mounted) {
      setState(() {
        ProfileData = Map<String, dynamic>.from(data); // clone map to trigger UI
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    if(ProfileData==null){
      return Scaffold(
          appBar: AppBar(
            title: Text('Profile'),
          ),
      body: Center(child: CircularProgressIndicator(),),
      );
    }

    final originalURL = ProfileData!['avater_url'];
    final imageURL = originalURL != null && originalURL.isNotEmpty
        ? '$originalURL?t=${DateTime.now().millisecondsSinceEpoch}'
        : null;

    final username = ProfileData!['username'];
    final time = ProfileData!['created_at'];
    final parsedDate = DateTime.parse(time);
    final formatted = DateFormat('dd MMMM yyyy, hh:mm a').format(parsedDate);


    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: Stack(
              children : [ CircleAvatar(
                radius: 100,
                backgroundImage: imageURL!=null ? NetworkImage(imageURL) : null,
                child: imageURL==null ? Icon(Icons.person,size: 150,color: Colors.grey,):null
              ),
                Positioned(
                    bottom: 0,
                    right: 5,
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
                            color: Colors.blueAccent
                        ),
                        child: Icon(Icons.edit_outlined,color: Colors.white,),
                      ),
                    )
                )
              ]
            )
          ),
          SizedBox(height: 20,),
          Card(
            elevation: 1,
            margin: EdgeInsets.symmetric(horizontal: 10,vertical: 6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
            child: ListTile(
              title: Text('Username:',style: TextStyle(fontSize: 11),),
              subtitle: Text(username,style: TextStyle(fontSize: 21),),
              trailing: InkWell(
                  onTap: (){
                    showDialog(context: context, builder: (context) =>
                      AlertDialog(
                        title: Text('Update Username',style: TextStyle(fontSize: 21),),
                        content: TextField(
                          controller: usernameController,
                          decoration: InputDecoration(
                            hintText: 'Enter Username',
                            hintStyle: TextStyle(fontSize: 14)
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () async {
                              final userID = Supabase.instance.client.auth.currentUser!.id;
                              final newUsername = usernameController.text.trim();

                              if (newUsername.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Username cannot be empty')),
                                );
                                return;
                              }

                              await ProfileServices.updateUsername(newUsername, userID);
                              await loadProfile(); // 🔄 Refresh data
                              Navigator.pop(context); // Close the dialog

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('✅ Username updated')),
                              );
                            },
                            child: Text('Update'),
                          )

                        ],
                      )
                      ,);
                  },
                  child: Icon(Icons.edit_outlined, size: 21,)),
            ),
          ),
          Card(
            elevation: 1,
            margin: EdgeInsets.symmetric(horizontal: 10,vertical: 6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
            child: ListTile(
              title: Text('Joined On:',style: TextStyle(fontSize: 11),),
              subtitle: Text(formatted,style: TextStyle(fontSize: 18,fontWeight: FontWeight.w300),),
            ),
          )
        ],
      ),
    );
  }
}

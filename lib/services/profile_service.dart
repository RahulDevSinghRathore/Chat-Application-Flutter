import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileServices{
  static final _client = Supabase.instance.client;
  File? selectedImage;

  //upload image
  static Future<String?> uploadProfileImage(File file, String userID) async {
    try{
      final fileExt = file.path.split('.').last;
      final fileName = 'profile_$userID.$fileExt';
      final fileBytes = await file.readAsBytes();

      await _client.storage
      .from('avatars')
      .uploadBinary(fileName, fileBytes, fileOptions: FileOptions(upsert: true));

      final publicURL = _client.storage.from('avatars').getPublicUrl(fileName);
      return publicURL;
    }catch (e){
      print('Upload error: $e');
      return null;
    }
  }

  //save image url in profiles table
  static Future<void> updateProfileImageURL(String userID, String imageURL) async {
    print('🟡 Updating avater_url for userID: $userID');
    print('🌐 URL to save: $imageURL');
    try {
      final response =  await _client
          .from('profiles')
          .update({'avater_url': imageURL})
          .eq('id', userID)
          .select();
      print('✅ Supabase update response: $response');
    } catch (e){
      print('❌ Failed to update avater_url: $e');
    }
  }

  static Future<File?> pickAndUploadFromCamera() async {
    print('📷 pickAndUploadFromCamera() called');
    final ImagePicker picker = ImagePicker();

    try{
    final XFile? pickedImage = await picker.pickImage(source: ImageSource.camera);

    if (pickedImage == null) {
      print('No image selected.');
      return null;
    }
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      print('❌ ERROR: User not authenticated. Cannot upload image.');
      return null;
    }
    final userID = user.id;
      final file = File(pickedImage.path);
      final imageURL = await uploadProfileImage(file, userID);

      if (imageURL != null) {
        print('auth.uid() = ${Supabase.instance.client.auth.currentUser?.id}');
        await Supabase.instance.client.auth.refreshSession();
        await Future.delayed(Duration(milliseconds: 500));
        await updateProfileImageURL(userID, imageURL);
        print('userID = $userID');
        print("Image uploaded and URL saved: $imageURL");
        return file;
      } else {
        print("Upload failed");
      }
    }catch(e){
     print('❌ Exception occurred during image upload: $e');
   }
  }
  static Future<File?> pickAndUploadFromGallery() async {
    print('📷 pickAndUploadFromCamera() called');
    final ImagePicker picker = ImagePicker();

    try{
      final XFile? pickedImage = await picker.pickImage(source: ImageSource.gallery);

      if (pickedImage == null) {
        print('No image selected.');
        return null;
      }
      final user = Supabase.instance.client.auth.currentUser;

      if (user == null) {
        print('❌ ERROR: User not authenticated. Cannot upload image.');
        return null;
      }
      final userID = user.id;
      final file = File(pickedImage.path);
      final imageURL = await uploadProfileImage(file, userID);

      if (imageURL != null) {
        print('auth.uid() = ${Supabase.instance.client.auth.currentUser?.id}');
        await Supabase.instance.client.auth.refreshSession();
        await Future.delayed(Duration(milliseconds: 500));
        await updateProfileImageURL(userID, imageURL);
        print('userID = $userID');
        print("Image uploaded and URL saved: $imageURL");
        return file;
      } else {
        print("Upload failed");
      }
    }catch(e){
      print('❌ Exception occurred during image upload: $e');
    }
  }

  /*static Future<File?> pickAndUploadFromGallery() async {
    print('📷 pickAndUploadFromGallery() called');

    final ImagePicker picker = ImagePicker();
    try {
      final XFile? pickedImage = await picker.pickImage(source: ImageSource.gallery);
      if (pickedImage == null) {
        print('No image selected.');
        return null;
      }

      final user = Supabase.instance.client.auth.currentUser;

      if (user == null) {
        print('❌ ERROR: User not authenticated. Cannot upload image.');
        return null;
      }
      final userID = user.id;
      final file = File(pickedImage.path);
      final imageURL = await uploadProfileImage(file, userID);
        if (imageURL != null) {
          await updateProfileImageURL(userID, imageURL);
          print('✅ Image uploaded successfully: $imageURL');
          return file;
        } else {
          print('❌ Upload failed. imageURL is null');
        }
    } catch (e) {
      print('❌ Exception occurred during image upload: $e');
    }
  }*/


  //upload username
  static Future<void> uploadUsername(String username, String userID) async {
    print('Uploading userID: $userID, username: $username');
    print('userID: $userID');
    print('auth.uid(): ${Supabase.instance.client.auth.currentUser?.id}');
    try {
      await _client.from('profiles').insert({
        'id': userID,
        'username': username,
      });
      print('✅ Username uploaded to profiles table');
    } catch (e) {
      print('❌ Failed to insert into profiles table: $e');
    }
  }

  static Future<void> updateUsername(String username, String userID) async {
    try{
      await _client
          .from('profiles')
          .update({'username' : username})
          .eq('id', userID)
          .select();
      print('Username updated successfully');
    }catch (e){
      print('Failed to update username!!!');
    }
  }

  static Future<void> removeProfilePicture() async {
    final userID = Supabase.instance.client.auth.currentUser!.id;

    final response = await Supabase.instance.client
        .from('profiles')
        .update({'avater_url': null})
        .eq('id', userID)
        .select()
        .single(); // Ensure it returns a row

    if (response == null || response['avater_url'] != null) {
      throw Exception('Failed to remove profile picture.');
    }
  }


}

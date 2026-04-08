import 'package:chat_app/screens/login_screen.dart';
import 'package:chat_app/screens/setup_profile_picture.dart';
import 'package:chat_app/services/profile_service.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/online_service.dart';
import '../widgets/custom_widgets.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {

  TextEditingController usernameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passController = TextEditingController();

  Future<void> signUp(String username, String email, String password) async {
    print('⚙️ signUp() called with $username / $email');
    if (username == '' || email == '' || password == '') {
      await UiHelper.CustomAlertBox(context, 'Error', 'Enter valid credentials');
      return;
    }

    try {
      final AuthResponse response = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user != null) {
        final userID = response.user!.id;

        await ProfileServices.uploadUsername(username, userID);
        return;
      } else {
        await UiHelper.CustomAlertBox(context, 'Error', 'Signup failed. Try again.');
        return;
      }
    } on AuthException catch (ex) {
      await UiHelper.CustomAlertBox(context, 'Error', ex.message);
      return;
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: (){
          FocusScope.of(context).unfocus();
        },
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: SizedBox(
                      height: 200,
                      width: 200,
                      child: Lottie.asset('assets/animations/login_animation.json')),
                ),
                SizedBox(height: 20,),
                Padding(padding: EdgeInsets.symmetric(horizontal: 25),
                  child: UiHelper.CustomTextField('Username', usernameController, 'Enter username', false, Icons.person_rounded),
                ),
                SizedBox(height: 10,),
                Padding(padding: EdgeInsets.symmetric(horizontal: 25),
                  child: UiHelper.CustomTextField('Email', emailController, 'Enter email', false, Icons.email),
                ),
                SizedBox(height: 10,),
                Padding(padding: EdgeInsets.symmetric(horizontal: 25),
                  child: UiHelper.CustomTextField('Password', passController, 'Enter password', true, Icons.password),),
                SizedBox(height: 15,),
                UiHelper.CustomButton('Create Account', 55, 310, () async {
                  print('Button tapped');
                  await signUp(usernameController.text.toString(),emailController.text.toString(), passController.text.toString());
                  await OnlineService.setOnlineStatus(true); // ✅ Set online on login
                  Navigator.push(context, MaterialPageRoute(builder: (context) => ProfilePicture(),));
                  print('Button pressed');
                }),
                SizedBox(height: 20,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Already have an account?  ",style: TextStyle(color: Color(0xFF9E9E9E)),),
                    InkWell(
                        onTap: (){
                          Navigator.push(context, MaterialPageRoute(builder: (context) => LoginScreen(),));
                        },
                        child: Text('Login', style: TextStyle(decoration: TextDecoration.underline, color: Color(0xFFBB86FC)),)
                    )
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

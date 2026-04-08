import 'package:chat_app/screens/home_screen.dart';
import 'package:chat_app/screens/signup_screen.dart';
import 'package:chat_app/widgets/custom_widgets.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/online_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  TextEditingController usernameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passController = TextEditingController();

  Future<void> login(String email, String password) async {
    if (email == '' || password == '') {
      await UiHelper.CustomAlertBox(context, 'Error', 'Enter valid credentials');
      return; // ✅ stop navigation
    }

    try {
      final AuthResponse response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        // ✅ Only navigate if login success
        await OnlineService.setOnlineStatus(true); // ✅ Set online on login
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen()),
        );
      } else {
        // ⚠️ If login failed silently
        await UiHelper.CustomAlertBox(context, 'Error', 'Login failed. Try again.');
        return;
      }
    } on AuthException catch (ex) {
      await UiHelper.CustomAlertBox(context, 'Error', ex.message);
      return;
    } catch (e) {
      await UiHelper.CustomAlertBox(context, 'Error', 'Something went wrong.');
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
                  child: UiHelper.CustomTextField('Email', emailController, 'Enter email', false, Icons.email),
                ),
                SizedBox(height: 10,),
                Padding(padding: EdgeInsets.symmetric(horizontal: 25),
                child: UiHelper.CustomTextField('Password', passController, 'Enter password', true, Icons.password),),
                SizedBox(height: 15,),
                UiHelper.CustomButton('Login',
                  55,
                  310,
                    (){
                      print('Email: ${emailController.text}');
                      print('Password: ${passController.text}');
                      login(emailController.text.toString(), passController.text.toString());
                    }
                ),
                SizedBox(height: 20,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Don't have an account?  ",style: TextStyle(color: Color(0xFF9E9E9E)),),
                    InkWell(
                      onTap: (){
                        Navigator.push(context, MaterialPageRoute(builder: (context) => SignUpScreen(),));
                      },
                        child: Text('Sign Up', style: TextStyle(decoration: TextDecoration.underline, color: Color(0xFFBB86FC)),)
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

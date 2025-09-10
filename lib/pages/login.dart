import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:my_first_app/config/config.dart';
import 'package:my_first_app/model/request/customer_login_post_req.dart';
import 'package:my_first_app/model/response/customer_login_post_res.dart';
import 'package:my_first_app/pages/register.dart';
import 'package:my_first_app/pages/showtrip.dart';
import 'package:http/http.dart' as http;

class LoginPage extends StatefulWidget {
  LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String text = '';
  int number = 0;
  String phoneNo = '';
  var phoneCtl = TextEditingController();
  var passwordCtl = TextEditingController();
  String url = '';

  @override
  void initState() {
    super.initState();
    Configuration.getConfig().then((config) {
      url = config['apiEndpoint'];
    });
  }

  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(title: Text("LoginPage")),
      body: SingleChildScrollView(
        child: SizedBox(
          width: MediaQuery.of(context).size.width,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Image.asset('assets/images/2.jpeg', width: 500, height: 300),

              Padding(
                padding: const EdgeInsets.fromLTRB(30, 10, 30, 0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            "หมายเลขโทรศัพท์",
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      ],
                    ),
                    TextField(
                      controller: phoneCtl,
                      // onChanged: (value) {
                      //   phoneNo = value;
                      // },
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderSide: BorderSide(width: 1),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
                          child: Text(
                            "รหัสผ่าน",
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: TextField(
                            controller: passwordCtl,
                            obscureText: true,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderSide: BorderSide(width: 1),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: register,
                            child: const Text('ลงทะเบียนใหม่'),
                          ),
                          FilledButton(
                            onPressed: login,
                            child: const Text('เข้าสู่ระบบ'),
                          ),
                        ],
                      ),
                    ),
                    Text(text, style: TextStyle(fontSize: 16)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void register() {
    // setState(() {
    //   text = 'hello world';
    // });
    //log(text);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterPage()),
    );
  }

  void login() async {
    CustomerLoginPostRequest req = CustomerLoginPostRequest(
      phone: phoneCtl.text,
      password: passwordCtl.text,
    );

    http
        .post(
          Uri.parse("$url/customers/login"),
          headers: {"Content-Type": "application/json; charset=utf-8"},
          body: customerLoginPostRequestToJson(req),
        )
        .then((value) {
          CustomerLoginPostResponse customerLoginPostResponse =
              customerLoginPostResponseFromJson(value.body);

          log(customerLoginPostResponse.customer.fullname);
          log(customerLoginPostResponse.customer.email);
          log(value.body);

          Navigator.push(
            context,
            MaterialPageRoute(
              builder:(context) =>ShowtripPage(cid: customerLoginPostResponse.customer.idx),
            ),
          );
        })
        .catchError((error) {
          log('Error $error');
        });
  }

  // http.get(Uri.parse('http://10.160.130.254:3000/customers')).then((value) {
  //   log(value.body);
  // });

  // log(phoneCtl.text);
  // if (phoneCtl.text == '1111' && passwordCtl.text == '1234'){
  //   Navigator.push(
  //    context,
  //    MaterialPageRoute(builder: (context) => const ShowtripPage()),
  //    );
  // }else{
  //   setState(() {
  //     text = 'Phone mo or Password incorrect';
  //   });
  // }
  // setState(() {
  //   number++;
  //   text = 'Login time: ' + number.toString();
  // });
}

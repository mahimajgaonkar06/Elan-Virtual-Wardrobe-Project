import 'package:flutter/material.dart';
import 'app_router.dart';

void main()
{
  runApp(const ElanApp());
}  //this runs the main elan site

class ElanApp extends StatelessWidget
// creating a elanApp named widget because in flutter everything is widget

{
  const ElanApp({super.key});
  // key is the id of the widget

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false, //removes the red debug panel
      title: 'Elan',//browser tab's name
      routerConfig: router,
    );
  }
}
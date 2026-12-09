import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

void main() {
  runApp(basicApp());
}

// Flutter built in widget templates
class basicApp extends StatefulWidget {
  //Stateless has no internal
  //data that changes over time (static content)
  const basicApp({super.key}); //eg. rerendering a count

  @override
  State<basicApp> createState() => _basicAppState();
} //main rendering class, extends stateful widget to allow for dynamic content

class _basicAppState extends State<basicApp> {
  //state class that holds the state of the widget
  @override
  Widget build(BuildContext context) {
    //build method is called when UI is rendered
    return MaterialApp(
      home: Scaffold(
        //scaffold adds a screen iwht common UI elements like the app bar
        appBar: AppBar(
          //ctrl spacebar5 to see all the customisation options of the elemnt
          title: Text('Basic App'), //title of the app bar
          backgroundColor: Color.fromARGB(255, 90, 144, 148),
        ),
        body: Center(
          //right click, refactor tool to easily wrap
          child: Container(
            //like JAVA container, holds other widgets
            child: Center(
              //centers the child widget
              child: Text('Hello World!'), //text widget to display text
            ),
            margin: EdgeInsets.all(16.0), //adds margin around the container
            padding: EdgeInsets.all(16.0), //adds padding inside the container
            decoration: BoxDecoration(
              //adds decoration to the container
              color: Color.fromARGB(
                255,
                90,
                144,
                148,
              ), //background color of the container
              borderRadius: BorderRadius.circular(
                8.0,
              ), //rounds the corners of the container
            ),
            height: 200.0, //height of the container
            width: 200.0, //width of the container
          ),
        ),
      ),
    );
  }
}
//other body classes: column, row (main direction then cross),
//like java, main and cross axis alignment and flex ratios.
//stack (overlapping)
//also takes children, but are overlaid on top of each other
//floating action button automaticlaly adds
//listview (scrollable), gridview (scrollable)
//children are arguiments and automnatically scrollable

//builder, building widgets dynamiocally
//append .builder to the widget name or eg. ListView.builder
@Preview(name: 'Basic App', size: Size(390, 844))
Widget myWidget() {
  //widghet class name
  return basicApp();
}

import 'package:flutter/material.dart';


class DeluluMeterScreen extends StatelessWidget {
final int value;
const DeluluMeterScreen({super.key, required this.value});


@override
Widget build(BuildContext context) => Scaffold(
body: Center(child: Text('Delulu Meter: $value%', style: const TextStyle(fontSize: 32))),
);
}
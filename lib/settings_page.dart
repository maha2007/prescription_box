import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SettingsPage extends StatefulWidget {
  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController patientIdController = TextEditingController();
  TextEditingController dayController = TextEditingController();
  TextEditingController timeController = TextEditingController();
  TextEditingController compartmentController = TextEditingController();
  TextEditingController medicationController = TextEditingController();
  bool isLoading = false; // To show loading indicator

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  TextFormField(
                    controller: patientIdController,
                    decoration: InputDecoration(labelText: 'Patient ID'),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter Patient ID';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: dayController,
                    decoration: InputDecoration(labelText: 'Day'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter Day';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: timeController,
                    decoration: InputDecoration(labelText: 'Time (HH:MM)'),
                    keyboardType: TextInputType.datetime,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter Time';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: compartmentController,
                    decoration: InputDecoration(labelText: 'Compartment'),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter Compartment';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: medicationController,
                    decoration: InputDecoration(labelText: 'Medication'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter Medication';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20.0),
                  ElevatedButton(
                    onPressed: isLoading ? null : _submitForm,
                    child: Text('Submit'),
                  ),
                ],
              ),
            ),
          ),
          if (isLoading)
            Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });

      try {
        final response = await http.post(
          Uri.parse('http://10.10.10.81:3000/prescriptions'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'patient_id': int.parse(patientIdController.text),
            'day': dayController.text,
            'time': timeController.text,
            'compartment': int.parse(compartmentController.text),
            'medication': medicationController.text,
          }),
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          // Successfully added prescription schedule
          _showSuccessDialog();
        } else {
          final errorResponse = jsonDecode(response.body);
          _showErrorDialog('Failed to add prescription schedule: ${errorResponse['details']}');
        }
      } catch (e) {
        _showErrorDialog('Error: $e');
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Success'),
          content: Text('Prescription schedule added successfully. Do you want to add another?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                _clearForm();
              },
              child: Text('Yes'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                Navigator.of(context).pop(); // Go back to the previous screen
              },
              child: Text('No'),
            ),
          ],
        );
      },
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Error'),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _clearForm() {
    patientIdController.clear();
    dayController.clear();
    timeController.clear();
    compartmentController.clear();
    medicationController.clear();
  }
}

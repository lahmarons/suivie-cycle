import 'package:femmeapplication/screens/suivi.dart';
import 'package:flutter/material.dart';

class CalendrierPage extends StatefulWidget {
  final int cycleLength;
  final int periodLength;
  DateTime lastPeriodStart;

  CalendrierPage({
    required this.cycleLength,
    required this.periodLength,
    required this.lastPeriodStart,
  });

  @override
  _CalendrierPageState createState() => _CalendrierPageState();
}

class _CalendrierPageState extends State<CalendrierPage> {
  TextEditingController _cycleLengthController = TextEditingController();
  TextEditingController _periodLengthController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cycleLengthController.text = widget.cycleLength.toString();
    _periodLengthController.text = widget.periodLength.toString();
  }

  @override
  void dispose() {
    _cycleLengthController.dispose();
    _periodLengthController.dispose();
    super.dispose();
  }

  void _updateLastPeriodStart(DateTime selectedDay) {
    setState(() {
      widget.lastPeriodStart = selectedDay;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                padding: EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SizedBox(height: 100),
                    Text(
                      'Veuillez entrer vos données',
                      style: TextStyle(
                        color: Colors.pink,
                        fontSize: 20.0,
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    SizedBox(height: 20),
                    _buildLabelTextField(
                      labelText: 'Cycle Length (days)',
                      controller: _cycleLengthController,
                      explanation:
                          'Entrez la longueur de votre cycle en jours.',
                    ),
                    SizedBox(height: 20),
                    _buildLabelTextField(
                      labelText: 'Period Length (days)',
                      controller: _periodLengthController,
                      explanation: 'Entrez la durée de votre période en jours.',
                    ),
                    SizedBox(height: 40),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SuiviPage(
                              cycleLength: int.parse(_cycleLengthController.text),
                              periodLength: int.parse(_periodLengthController.text),
                              lastPeriodStart: widget.lastPeriodStart,
                              updateLastPeriodStart: _updateLastPeriodStart,
                            ),
                          ),
                        );
                      },
                      child: Text(
                        'Suivant',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                            horizontal: 40.0, vertical: 15.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        side: BorderSide(color: Colors.black, width: 2.0),
                        backgroundColor: Colors.pink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 50,
            left: 10,
            child: GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.pink,
                  border: Border.all(color: Colors.black, width: 2),
                ),
                padding: EdgeInsets.all(10),
                child: Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabelTextField({
    required String labelText,
    required TextEditingController controller,
    required String explanation,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelText,
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20.0),
            border: Border.all(color: Colors.black, width: 2.0),
          ),
          child: TextFormField(
            controller: controller,
            decoration: InputDecoration(
              border: InputBorder.none,
            ),
            keyboardType: TextInputType.number,
            style: TextStyle(color: Colors.black),
          ),
        ),
        SizedBox(height: 4),
        Text(
          explanation,
          style: TextStyle(
            color: Colors.black54,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}

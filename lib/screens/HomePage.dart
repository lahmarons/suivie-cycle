import 'package:flutter/material.dart';
import 'calenderier.dart'; // Assurez-vous d'importer depuis le bon chemin

class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF875AA),
              Color(0xFFFFDFDF),
              Color(0xFFFFF8DB),
              Color.fromARGB(255, 255, 255, 255),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(height: 80.0), // Add some space at the top
              // Logo and welcome text
              Container(
                margin: EdgeInsets.only(bottom: 50.0),
                child: Column(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'lib/assets/logo.png',
                        width: 250.0,
                        height: 250.0,
                        fit: BoxFit.cover,
                      ),
                    ),
                    SizedBox(height: 40.0),
                    Text(
                      'Bienvenue dans Calendrier Féminin',
                      style: TextStyle(
                        fontSize: 20.0,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 246, 163, 189),
                      ),
                    ),
                    SizedBox(height: 45.0),
                    RichText(
                      text: TextSpan(
                        text: '"Écoutez votre corps. ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        children: <TextSpan>[
                          TextSpan(
                            text: 'C\'est le début d\'un nouveau jour."',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 70.0),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CalendrierPage(
                              cycleLength: 28,
                              periodLength: 5,
                              lastPeriodStart: DateTime.now(),
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 40.0, vertical: 15.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.0),
                          side: BorderSide(color: Colors.black, width: 2.0),
                        ),
                      ),
                      child: Text(
                        'Commencer',
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

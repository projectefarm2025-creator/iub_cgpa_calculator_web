import 'package:flutter/material.dart';

void main() {
  runApp(const CGPAApp());
}

class CGPAApp extends StatelessWidget {
  const CGPAApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IUB CGPA Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController cgpaController = TextEditingController(text: "3.00");
  final TextEditingController creditController = TextEditingController(text: "90");

  double currentCGPA = 3.0;
  int currentCredits = 90;

  final List<CourseRow> courseRows = [];
  final List<RetakeRow> retakeRows = [];

  final Map<String, double> gradeMap = {
    "A": 4.0,
    "A-": 3.7,
    "B+": 3.3,
    "B": 3.0,
    "B-": 2.7,
    "C+": 2.3,
    "C": 2.0,
    "C-": 1.7,
    "D+": 1.3,
    "D": 1.0,
    "F": 0.0,
  };

  final List<String> grades = ["A", "A-", "B+", "B", "B-", "C+", "C", "C-", "D+", "D", "F"];
  final List<String> retakeGrades = ["A-", "B+", "B", "B-", "C+", "C", "C-", "D+", "D", "F"];

  @override
  void initState() {
    super.initState();
    addCourseRow();
  }

  void calculateCGPA() {
    double totalPoints = double.tryParse(cgpaController.text) ?? 0.0;
    int totalCredits = int.tryParse(creditController.text) ?? 0;
    totalPoints *= totalCredits;

    // Normal courses
    for (var row in courseRows) {
      int credit = int.tryParse(row.creditController.text) ?? 0;
      String grade = row.selectedGrade;
      totalPoints += (gradeMap[grade] ?? 0) * credit;
      totalCredits += credit;
    }

    // Retake courses
    for (var row in retakeRows) {
      int credit = int.tryParse(row.creditController.text) ?? 0;
      String prev = row.prevGrade;
      String desired = row.desiredGrade;
      totalPoints -= (gradeMap[prev] ?? 0) * credit;
      totalPoints += (gradeMap[desired] ?? 0) * credit;
      totalCredits += credit;
    }

    setState(() {
      currentCGPA = totalCredits > 0 ? totalPoints / totalCredits : 0.0;
    });
  }

  void addCourseRow() {
    setState(() {
      courseRows.add(CourseRow(
        selectedGrade: "A",
        grades: grades,
        onChanged: calculateCGPA,
      ));
    });
  }

  void addRetakeRow() {
    setState(() {
      retakeRows.add(RetakeRow(
        prevGrade: "A-",
        desiredGrade: "A",
        grades: grades,
        retakeGrades: retakeGrades,
        onChanged: calculateCGPA,
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Gradient Header
            Container(
              width: double.infinity,
              height: 90,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4A90E2), Color(0xFF50E3C2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              alignment: Alignment.center,
              child: const Text(
                "IUB CGPA Calculator",
                style: TextStyle(
                    fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // CGPA Display
                    Text(
                      "Your CGPA: ${currentCGPA.toStringAsFixed(2)}",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                    const SizedBox(height: 12),

                    // Input CGPA & Credits
                    Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 5,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Text("Your CGPA: "),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: cgpaController,
                                keyboardType:
                                const TextInputType.numberWithOptions(decimal: true),
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onChanged: (val) => calculateCGPA(),
                              ),
                            ),
                            const SizedBox(width: 16),
                            const Text("Credits: "),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: creditController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onChanged: (val) => calculateCGPA(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Courses Section
                    Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 5,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Text(
                              "Courses",
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),

                            // **Column Headers**
                            if (courseRows.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: const [
                                    Expanded(flex: 2, child: Text("Course Name")),
                                    SizedBox(width: 6),
                                    Expanded(flex: 1, child: Text("Credit")),
                                    SizedBox(width: 6),
                                    Expanded(flex: 1, child: Text("Grade")),
                                    SizedBox(width: 40),
                                  ],
                                ),
                              ),

                            Column(children: courseRows),
                            TextButton.icon(
                              onPressed: addCourseRow,
                              icon: const Icon(Icons.add, color: Colors.green),
                              label: const Text("Add Course",
                                  style: TextStyle(color: Colors.green)),
                            )
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Retakes Section
                    Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 5,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Text(
                              "Retakes",
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),

                            // **Column Headers**
                            if (retakeRows.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: const [
                                    Expanded(flex: 2, child: Text("Course Name")),
                                    SizedBox(width: 6),
                                    Expanded(flex: 1, child: Text("Credit")),
                                    SizedBox(width: 6),
                                    Expanded(flex: 1, child: Text("Prev Grade")),
                                    SizedBox(width: 6),
                                    Expanded(flex: 1, child: Text("Desired Grade")),
                                    SizedBox(width: 40),
                                  ],
                                ),
                              ),

                            Column(children: retakeRows),
                            TextButton.icon(
                              onPressed: addRetakeRow,
                              icon: const Icon(Icons.add, color: Colors.red),
                              label: const Text("Add Retake",
                                  style: TextStyle(color: Colors.red)),
                            )
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "©️ Md Abdullah Ibna Al Kader Maruf, Dept. of EEE, IUB",
                      textAlign: TextAlign.center,
                      style:
                      TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======= CourseRow Widget =======
class CourseRow extends StatefulWidget {
  final List<String> grades;
  final String selectedGrade;
  final VoidCallback onChanged;

  CourseRow(
      {super.key,
        required this.grades,
        required this.selectedGrade,
        required this.onChanged});

  final TextEditingController courseController = TextEditingController();
  final TextEditingController creditController = TextEditingController(text: "3");

  @override
  State<CourseRow> createState() => _CourseRowState();
}

class _CourseRowState extends State<CourseRow> {
  late String selectedGrade;

  @override
  void initState() {
    super.initState();
    selectedGrade = widget.selectedGrade;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: TextField(
              controller: widget.courseController,
              decoration: InputDecoration(
                hintText: "Course",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onChanged: (val) => widget.onChanged(),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 1,
            child: TextField(
              controller: widget.creditController,
              decoration: InputDecoration(
                hintText: "Cr",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              keyboardType: TextInputType.number,
              onChanged: (val) => widget.onChanged(),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 1,
            child: DropdownButtonFormField<String>(
              value: selectedGrade,
              items: widget.grades
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) {
                setState(() => selectedGrade = val!);
                widget.onChanged();
              },
              decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.black),
            onPressed: () {
              final parent = context.findAncestorStateOfType<_HomePageState>();
              parent?.setState(() {
                parent.courseRows.remove(widget);
                parent.calculateCGPA();
              });
            },
          ),
        ],
      ),
    );
  }
}

// ======= RetakeRow Widget =======
class RetakeRow extends StatefulWidget {
  final List<String> grades;
  final List<String> retakeGrades;
  final String prevGrade;
  final String desiredGrade;
  final VoidCallback onChanged;

  RetakeRow({
    super.key,
    required this.grades,
    required this.retakeGrades,
    required this.prevGrade,
    required this.desiredGrade,
    required this.onChanged,
  });

  final TextEditingController courseController = TextEditingController();
  final TextEditingController creditController = TextEditingController(text: "3");

  @override
  State<RetakeRow> createState() => _RetakeRowState();
}

class _RetakeRowState extends State<RetakeRow> {
  late String prevGrade;
  late String desiredGrade;

  @override
  void initState() {
    super.initState();
    prevGrade = widget.prevGrade;
    desiredGrade = widget.desiredGrade;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: TextField(
              controller: widget.courseController,
              decoration: InputDecoration(
                  hintText: "Course",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8)),
              onChanged: (val) => widget.onChanged(),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 1,
            child: TextField(
              controller: widget.creditController,
              decoration: InputDecoration(
                  hintText: "Cr",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8)),
              keyboardType: TextInputType.number,
              onChanged: (val) => widget.onChanged(),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 1,
            child: DropdownButtonFormField<String>(
              value: prevGrade,
              items: widget.retakeGrades
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) {
                setState(() => prevGrade = val!);
                widget.onChanged();
              },
              decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 1,
            child: DropdownButtonFormField<String>(
              value: desiredGrade,
              items: widget.grades
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) {
                setState(() => desiredGrade = val!);
                widget.onChanged();
              },
              decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.black),
            onPressed: () {
              final parent = context.findAncestorStateOfType<_HomePageState>();
              parent?.setState(() {
                parent.retakeRows.remove(widget);
                parent.calculateCGPA();
              });
            },
          ),
        ],
      ),
    );
  }
}

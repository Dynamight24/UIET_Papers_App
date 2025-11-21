import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:uiet_papers/models/paper.dart';
import 'package:uiet_papers/services/api.dart';
import 'package:uiet_papers/widgets/section_card.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<String> branches = ['CSE', 'IT', 'ECE', 'EEE', 'ME', 'BIOTECH'];

  // Search filters
  String filterBranch = '';
  String filterSubject = '';
  String filterYear = '';
  String filterSemester = '';
  String filterExamType = '';

  // Upload meta
  String metaTitle = '';
  String metaBranch = '';
  String metaSubject = '';
  String metaYear = '';
  String metaSemester = '';
  String metaExamType = '';

  List<Paper> papers = [];
  bool searchLoading = false;
  bool uploadLoading = false;
  PlatformFile? pickedFile;
  String message = '';

  @override
  void initState() {
    super.initState();
    loadPapers();
  }

  Map<String, String> _filters() => {
        'branch': filterBranch,
        'subject': filterSubject,
        'year': filterYear,
        'semester': filterSemester,
        'examType': filterExamType,
      };

  Future<void> loadPapers() async {
    setState(() => searchLoading = true);
    try {
      final res = await ApiService.fetchPapers(_filters());
      setState(() {
        papers = res;
        message = '';
      });
    } catch (e) {
      setState(() {
        papers = [];
        message = 'Error: $e';
      });
    } finally {
      setState(() => searchLoading = false);
    }
  }

  Future<void> pickFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf'], withData: false);
    if (result == null) return;
    final file = result.files.first;
    final sizeMB = (file.size) / (1024 * 1024);
    setState(() {
      pickedFile = file;
      if (sizeMB > 5) {
        message = 'File too large (${sizeMB.toStringAsFixed(2)} MB). Max 5 MB. Please compress it.';
      } else {
        message = 'Selected file: ${file.name} (${sizeMB.toStringAsFixed(2)} MB)';
      }
    });
  }

  Future<void> upload() async {
    if (pickedFile == null) {
      setState(() => message = 'Choose a PDF');
      return;
    }
    if (pickedFile!.size > 5 * 1024 * 1024) {
      setState(() => message = 'File exceeds 5 MB limit');
      return;
    }
    if (metaTitle.isEmpty || metaBranch.isEmpty || metaSubject.isEmpty || metaYear.isEmpty || metaSemester.isEmpty) {
      setState(() => message = 'Please fill required metadata');
      return;
    }

    setState(() => uploadLoading = true);
    try {
      final metaPayload = {
        'title': metaTitle,
        'branch': metaBranch,
        'subject': metaSubject,
        'year': int.tryParse(metaYear) ?? 0,
        'semester': int.tryParse(metaSemester) ?? 0,
        'exam_type': metaExamType,
      };
      final filePath = pickedFile!.path!;
      final resp = await ApiService.uploadPaper(meta: metaPayload, filePath: filePath);
      setState(() {
        message = resp == 'success' ? 'Upload successful ✔' : resp;
      });
      await loadPapers();
    } catch (e) {
      setState(() => message = 'Upload error: $e');
    } finally {
      setState(() => uploadLoading = false);
    }
  }

  Widget _buildSearchSection() {
    return SectionCard(
      title: 'Search Papers',
      child: Column(
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 160,
                child: DropdownButtonFormField<String>(
                  value: filterBranch.isEmpty ? null : filterBranch,
                  decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
                  hint: const Text('Branch'),
                  items: branches.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                  onChanged: (v) => setState(() => filterBranch = v ?? ''),
                ),
              ),
              SizedBox(width: 160, child: TextFormField(decoration: const InputDecoration(hintText: 'Subject', contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)), onChanged: (v) => setState(() => filterSubject = v))),
              SizedBox(width: 120, child: TextFormField(decoration: const InputDecoration(hintText: 'Year', contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)), keyboardType: TextInputType.number, onChanged: (v) => setState(() => filterYear = v))),
              SizedBox(width: 120, child: TextFormField(decoration: const InputDecoration(hintText: 'Semester', contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)), keyboardType: TextInputType.number, onChanged: (v) => setState(() => filterSemester = v))),
              SizedBox(
                width: 160,
                child: DropdownButtonFormField<String>(
                  value: filterExamType.isEmpty ? null : filterExamType,
                  decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
                  hint: const Text('Exam Type'),
                  items: const [DropdownMenuItem(value: 'MIDSEM', child: Text('MIDSEM')), DropdownMenuItem(value: 'ENDSEM', child: Text('ENDSEM'))],
                  onChanged: (v) => setState(() => filterExamType = v ?? ''),
                ),
              ),
              SizedBox(
                width: 140,
                child: ElevatedButton(
                  onPressed: searchLoading ? null : loadPapers,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3498DB)),
                  child: searchLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Search'),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildUploadSection() {
    return SectionCard(
      title: 'Upload Paper',
      child: Column(
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(width: 220, child: TextFormField(decoration: const InputDecoration(hintText: 'Title', contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)), onChanged: (v) => setState(() => metaTitle = v))),
              SizedBox(width: 160, child: DropdownButtonFormField<String>(value: metaBranch.isEmpty ? null : metaBranch, decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)), hint: const Text('Branch'), items: branches.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(), onChanged: (v) => setState(() => metaBranch = v ?? ''))),
              SizedBox(width: 160, child: TextFormField(decoration: const InputDecoration(hintText: 'Subject', contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)), onChanged: (v) => setState(() => metaSubject = v))),
              SizedBox(width: 120, child: TextFormField(decoration: const InputDecoration(hintText: 'Year', contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)), keyboardType: TextInputType.number, onChanged: (v) => setState(() => metaYear = v))),
              SizedBox(width: 120, child: TextFormField(decoration: const InputDecoration(hintText: 'Semester', contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)), keyboardType: TextInputType.number, onChanged: (v) => setState(() => metaSemester = v))),
              SizedBox(width: 160, child: DropdownButtonFormField<String>(value: metaExamType.isEmpty ? null : metaExamType, decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)), hint: const Text('Exam Type'), items: const [DropdownMenuItem(value: 'MIDSEM', child: Text('MIDSEM')), DropdownMenuItem(value: 'ENDSEM', child: Text('ENDSEM'))], onChanged: (v) => setState(() => metaExamType = v ?? ''))),
              SizedBox(width: 220, child: OutlinedButton(onPressed: pickFile, child: const Text('Choose PDF'))),
              SizedBox(width: 140, child: ElevatedButton(onPressed: (uploadLoading || (pickedFile != null && pickedFile!.size > 5 * 1024 * 1024)) ? null : upload, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2ECC71)), child: uploadLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Upload'))),
              SizedBox(width: 400, child: Text(message, style: TextStyle(color: message.toLowerCase().contains('error') || message.toLowerCase().contains('too large') || message.toLowerCase().contains('exceeds') ? Colors.red : Colors.black54))),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildResultsSection() {
    return SectionCard(
      title: 'Results (\${papers.length})',
      child: Column(
        children: [
          if (searchLoading) const Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator())
          else if (papers.isEmpty)
            const Padding(padding: EdgeInsets.all(8.0), child: Text('No papers to display. Use search to load papers.'))
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Title')),
                  DataColumn(label: Text('Branch')),
                  DataColumn(label: Text('Subject')),
                  DataColumn(label: Text('Year')),
                  DataColumn(label: Text('Sem')),
                  DataColumn(label: Text('Type')),
                  DataColumn(label: Text('File')),
                ],
                rows: papers.map((p) {
                  return DataRow(cells: [
                    DataCell(Text(p.title)),
                    DataCell(Text(p.branch)),
                    DataCell(Text(p.subject)),
                    DataCell(Text(p.year.toString())),
                    DataCell(Text(p.semester.toString())),
                    DataCell(Text(p.examType)),
                    DataCell(IconButton(icon: const Icon(Icons.visibility), onPressed: () async {
                      final uri = Uri.parse(p.fileUrl);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot open file URL')));
                      }
                    })),
                  ]);
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('UIET Past Papers'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF2C3E50),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFFDFF9FB), borderRadius: BorderRadius.circular(8), border: const Border(left: BorderSide(color: Color(0xFF00A8FF), width: 6))),
              child: const Text("I've tried to make finding previous years' question papers during exam season a lot easier for you.🫰🏻\nTo make this a useful resource for yourself and upcoming UIETians, please contribute by adding papers with the correct title, branch, year, and a proper description.♥️ 📚", style: TextStyle(fontSize: 15, height: 1.5)),
            ),
            const SizedBox(height: 20),
            _buildSearchSection(),
            const SizedBox(height: 20),
            _buildUploadSection(),
            const SizedBox(height: 20),
            _buildResultsSection(),
            const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(onPressed: () async {
        const url = 'https://drive.google.com/file/d/1qsvJ1ymNztSjLyhSjmM3rcK-Yf4akoqe/view?usp=drive_link';
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
      }, label: const Text('Buy me GTA 6! 🎮'), icon: const Icon(Icons.qr_code)),
    );
  }
}

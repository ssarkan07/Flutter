import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/object_controller.dart';
import '../models/object_model.dart';

class EditScreen extends StatelessWidget {
  final ObjectController objectController = Get.find();

  // Controllers
  late final TextEditingController nameController;
  late final TextEditingController dataController;
  late final TextEditingController idController;
  late final ObjectModel object;

  // Theme Colors
  final Color primaryColor = Colors.deepPurple;
  final Color backgroundColor = Colors.grey[100]!;

  EditScreen() {
    object = Get.arguments;
    idController = TextEditingController(text: object.id);
    nameController = TextEditingController(text: object.name);
    // Pretty print the existing JSON data
    dataController = TextEditingController(
      text: JsonEncoder.withIndent('  ').convert(object.data),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryColor,
        title: Text('Edit Object', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section 1: Basic Info
            Text(
              "Basic Information",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey[600], letterSpacing: 1),
            ),
            SizedBox(height: 15),

            // Read-Only ID Field
            _buildInputField(
              controller: idController,
              label: 'Unique ID (Read-only)',
              hint: '',
              icon: Icons.lock_outline_rounded,
              isReadOnly: true,
            ),

            SizedBox(height: 16),

            _buildInputField(
              controller: nameController,
              label: 'Object Name',
              hint: 'e.g. Super Widget',
              icon: Icons.label_outline_rounded,
            ),

            SizedBox(height: 30),

            // Section 2: Data Editor
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Data Attributes",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey[600], letterSpacing: 1),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.withOpacity(0.5)),
                  ),
                  child: Text("JSON Format", style: TextStyle(fontSize: 10, color: Colors.orange[800], fontWeight: FontWeight.bold)),
                )
              ],
            ),
            SizedBox(height: 15),

            _buildJsonEditor(),

            SizedBox(height: 40),

            // Update Button
            Obx(() => SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: objectController.isLoading.value ? null : () => _updateObject(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[600], // Green for update action
                  elevation: 5,
                  shadowColor: Colors.green.withOpacity(0.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: objectController.isLoading.value
                    ? SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_outline, color: Colors.white),
                    SizedBox(width: 10),
                    Text('Update Object', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isReadOnly = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isReadOnly ? Colors.grey[200] : Colors.white, // Grey out if read-only
        borderRadius: BorderRadius.circular(16),
        boxShadow: isReadOnly ? [] : [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            spreadRadius: 2,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        readOnly: isReadOnly,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: isReadOnly ? Colors.grey[600] : Colors.black87,
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
          prefixIcon: Icon(icon, color: isReadOnly ? Colors.grey : primaryColor.withOpacity(0.7)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        ),
      ),
    );
  }

  Widget _buildJsonEditor() {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Color(0xFF2D2D2D),
              borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Icon(Icons.code, color: Colors.white54, size: 16),
                SizedBox(width: 8),
                Text('editor.json', style: TextStyle(color: Colors.white54, fontSize: 12, fontFamily: 'monospace')),
                Spacer(),
                // Revert/Clear button
                InkWell(
                  onTap: () => dataController.text = "{\n  \n}",
                  child: Icon(Icons.refresh, color: Colors.white30, size: 16),
                )
              ],
            ),
          ),
          // Editor
          TextField(
            controller: dataController,
            maxLines: 12,
            style: TextStyle(
              fontFamily: 'monospace',
              color: Color(0xFF9CDCFE),
              fontSize: 14,
              height: 1.5,
            ),
            decoration: InputDecoration(
              hintText: '{\n  "key": "value"\n}',
              hintStyle: TextStyle(color: Colors.white24),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
            keyboardType: TextInputType.multiline,
            // Smart Indentation Logic
            onChanged: (value) {
              _handleAutoIndent(value, dataController);
            },
          ),
        ],
      ),
    );
  }

  // --- Logic ---

  void _handleAutoIndent(String value, TextEditingController controller) {
    final selection = controller.selection;
    if (selection.baseOffset < 0 || selection.baseOffset > value.length) return;

    if (selection.baseOffset > 0) {
      final charBefore = value.substring(selection.baseOffset - 1, selection.baseOffset);

      if (charBefore == '\n') {
        String textBeforeCursor = value.substring(0, selection.baseOffset - 1);
        int lastNewLineIndex = textBeforeCursor.lastIndexOf('\n');
        String previousLine = (lastNewLineIndex == -1)
            ? textBeforeCursor
            : textBeforeCursor.substring(lastNewLineIndex + 1);

        String indentation = "";
        for (int i = 0; i < previousLine.length; i++) {
          if (previousLine[i] == ' ' || previousLine[i] == '\t') {
            indentation += previousLine[i];
          } else {
            break;
          }
        }

        if (previousLine.trim().endsWith('{')) {
          indentation += "  ";
        }

        if (indentation.isNotEmpty) {
          String newText = value.substring(0, selection.baseOffset) +
              indentation +
              value.substring(selection.baseOffset);

          controller.value = TextEditingValue(
            text: newText,
            selection: TextSelection.collapsed(offset: selection.baseOffset + indentation.length),
          );
        }
      }
    }
  }

  void _updateObject() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (nameController.text.trim().isEmpty) {
      _showError('Missing Information', 'Please provide a name for the object.');
      return;
    }

    Map<String, dynamic> data;
    try {
      data = json.decode(dataController.text.trim());
    } catch (e) {
      _showError('JSON Error', 'The data format is invalid. Please check your JSON syntax.');
      return;
    }

    final updatedObject = ObjectModel(
      id: object.id,
      name: nameController.text.trim(),
      data: data,
    );

    await objectController.updateObject(object.id, updatedObject);

    Get.offNamedUntil('/detail', (route) => route.settings.name == '/home', arguments: updatedObject);
  }

  void _showError(String title, String message) {
    Get.snackbar(
      title,
      message,
      backgroundColor: Colors.redAccent,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: EdgeInsets.all(20),
      borderRadius: 12,
      icon: Icon(Icons.error_outline, color: Colors.white),
      duration: Duration(seconds: 3),
    );
  }
}
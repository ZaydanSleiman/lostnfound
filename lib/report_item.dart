import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'item_list.dart';

class ReportItemPage extends StatefulWidget {
  @override
  _ReportItemPageState createState() => _ReportItemPageState();
}

class _ReportItemPageState extends State<ReportItemPage> {
  final _formKey = GlobalKey<FormState>();
  String _itemTitle = '';
  String _selectedType = 'Electronics';
  bool _lostStatus = true;
  bool _isSubmitting = false;

  Future<void> submitItem() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final response = await http.post(
      Uri.parse("http://zaydan.atwebpages.com/lostfound/addItem.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": _itemTitle,
        "category": _selectedType,
        "status": _lostStatus ? "Lost" : "Found",
      }),
    );

    setState(() => _isSubmitting = false);

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      if (result["message"] == "Item added successfully") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Thanks! Your item was submitted.")),
        );
        _formKey.currentState!.reset();
        setState(() {
          _itemTitle = '';
          _selectedType = 'Electronics';
          _lostStatus = true;
        });
      } else {
        print("Server error: ${result["error"]}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Oops: ${result["error"]}")),
        );
      }
    } else {
      print("HTTP error: ${response.statusCode}");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Server error: ${response.statusCode}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(
        title: Text("Report Lost/Found Item"),
        backgroundColor: Colors.grey, 
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  TextFormField(
                    decoration: InputDecoration(labelText: "Item Name"),
                    validator: (val) =>
                        val == null || val.isEmpty ? "Please enter a name" : null,
                    onChanged: (val) => _itemTitle = val,
                  ),
                  SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedType,
                    decoration: InputDecoration(labelText: "Categories"),
                    items: ["Electronics", "Books", "Clothing", "Others"]
                        .map((type) =>
                            DropdownMenuItem(value: type, child: Text(type)))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedType = val!),
                  ),
                  CheckboxListTile(
                    title: Text("Is this item lost?"),
                    value: _lostStatus,
                    onChanged: (val) => setState(() => _lostStatus = val!),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  SizedBox(height: 24),
                  _isSubmitting
                      ? CircularProgressIndicator()
                      : ElevatedButton(
                          onPressed: submitItem,
                          child: Text("Submit"),
                        ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ItemListPage()),
                      );
                    },
                    child: Text("View Submitted Items"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

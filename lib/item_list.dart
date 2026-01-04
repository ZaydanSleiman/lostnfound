import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ItemListPage extends StatefulWidget {
  @override
  _ItemListPageState createState() => _ItemListPageState();
}

class _ItemListPageState extends State<ItemListPage> {
  List items = [];
  bool isLoading = true;

  Future<void> fetchItems() async {
    final response = await http.get(
      Uri.parse("http://zaydan.atwebpages.com/lostfound/getItems.php"),
    );

    if (response.statusCode == 200) {
      setState(() {
        items = json.decode(response.body);
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
      print("Failed to load items: ${response.statusCode}");
    }
  }

  Future<void> deleteItem(String id) async {
    final response = await http.post(
      Uri.parse("http://zaydan.atwebpages.com/lostfound/deleteItem.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"id": id}),
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      if (result["message"] == "Item deleted") {
        setState(() {
          items.removeWhere((item) => item['id'] == id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Item deleted")),
        );
      } else {
        print("Delete error: ${result["error"]}");
      }
    } else {
      print("HTTP error: ${response.statusCode}");
    }
  }

  @override
  void initState() {
    super.initState();
    fetchItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: Text("Lost & Found Items"),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                isLoading = true;
              });
              fetchItems();
            },
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? Center(child: Text("No items found"))
              : ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        leading: Icon(Icons.search),
                        title: Text(item['name']),
                        subtitle: Text("${item['category']} - ${item['status']}"),
                        trailing: IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deleteItem(item['id']),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

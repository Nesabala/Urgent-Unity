import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home_page.dart';
import 'DangerPage.dart';
import 'Notifications.dart';

class RequestFormPage extends StatefulWidget {
  const RequestFormPage({super.key});
  @override
  State<RequestFormPage> createState() => _RequestFormPageState();
}

class _RequestFormPageState extends State<RequestFormPage> {
  final Color primary = const Color(0xFF4A6CF7);
  final _formKey = GlobalKey<FormState>();

  String? helpType;
  String? name;
  String? phone;
  String? address;
  int? quantity;

  List<String> selectedOptions = [];
  String? selectedRadio;

  void resetDynamicInputs() {
    selectedOptions = [];
    selectedRadio = null;
  }

  final List<String> medicineList = [
    "Amoxicillin", "Aspirin", "Atorvastatin", "Azithromycin", "Bandages", "Beclomethasone",
    "Betadine", "Budesonide", "Calcium tablets", "Cetirizine", "Chlorpheniramine", "Ciprofloxacin",
    "Clopidogrel", "Cough syrup", "Diphenhydramine", "Domperidone", "Doxycycline", "Enalapril",
    "Eye drops", "Folic acid", "Furosemide", "Gauze", "Glibenclamide", "Glucose tablets",
    "Heparin", "Hydrochlorothiazide", "Hydrocortisone", "Ibuprofen", "Insulin", "Iron tablets",
    "Ipratropium", "Levofloxacin", "Loperamide", "Loratadine", "Losartan", "Medical Tape",
    "Meclizine", "Metformin", "Metronidazole", "Multivitamin", "Omeprazole", "Ondansetron",
    "ORS Sachets", "Pain balm", "Pantoprazole", "Paracetamol", "Prednisone", "Ranitidine",
    "Rehydration salts", "Salbutamol", "Simvastatin", "Thermometer", "Throat lozenges",
    "Vitamin B12", "Vitamin C", "Warfarin", "Zinc tablets", "Antacid chewables", "Antiseptic cream"
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Relief Request Form'),
        backgroundColor: primary,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Card(
              color: Colors.white.withOpacity(0.95),
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildTextField("Name", Icons.person, (val) => name = val),
                    _buildTextField("Mobile Number", Icons.phone, (val) => phone = val, TextInputType.phone),
                    _buildTextField("Address", Icons.location_on, (val) => address = val),
                    _buildHelpTypeDropdown(),
                    if (helpType != null) _buildDynamicOptions(),
                    _buildTextField("Quantity", Icons.format_list_numbered, (val) => quantity = int.tryParse(val), TextInputType.number),
                    const SizedBox(height: 20),
                    _buildSubmitButton(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: _bottomNavBar(),
    );
  }

  Widget _buildTextField(String label, IconData icon, ValueChanged<String> onChanged,
      [TextInputType inputType = TextInputType.text]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextFormField(
        keyboardType: inputType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: primary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
          filled: true,
          fillColor: Colors.white,
        ),
        validator: (value) => value == null || value.isEmpty ? 'Required field' : null,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildHelpTypeDropdown() {
    const helpTypes = [
      'Food', 'Medicines', 'Clothes', 'Sanitary Products',
      'Baby Products', 'Boat and Rescue', 'Ambulance', 'Blood',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: DropdownButtonFormField<String>(
        value: helpType,
        decoration: InputDecoration(
          labelText: 'Help Needed',
          prefixIcon: Icon(Icons.help_outline, color: primary),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        ),
        items: helpTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
        onChanged: (val) {
          setState(() {
            helpType = val;
            resetDynamicInputs();
          });
        },
        validator: (val) => val == null ? 'Please select help type' : null,
      ),
    );
  }

  Widget _buildDynamicOptions() {
    switch (helpType) {
      case 'Medicines':
        return _buildScrollableCheckboxGroup(
          title: 'Select Medicines (50+ items)',
          options: medicineList,
        );
      case 'Clothes':
        return Column(
          children: [
            _buildRadioGroup('Gender', ['Male', 'Female', 'Children']),
            _buildCheckboxGroup('Clothing Type', ['Shirt', 'Pant', 'Sweater', 'Saree', 'Blanket']),
          ],
        );
      case 'Baby Products':
        return _buildCheckboxGroup('Baby Items', ['Diapers', 'Milk Powder', 'Wipes', 'Bottle', 'Baby Soap']);
      case 'Sanitary Products':
        return _buildCheckboxGroup('Sanitary Items', ['Pads', 'Tampons', 'Cups', 'Disposal Bags']);
      case 'Boat and Rescue':
        return _buildRadioGroup('People needing rescue', ['1-2', '3-5', '6-10', '10+']);
      case 'Ambulance':
        return _buildRadioGroup('Condition', ['Injury', 'Pregnancy', 'Chest Pain', 'Unconscious']);
      case 'Blood':
        return _buildCheckboxGroup('Blood Group(s)', ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-']);
      case 'Food':
        return _buildCheckboxGroup('Food Items', ['Cooked Meal', 'Dry Ration', 'Biscuits', 'Water', 'Baby Food']);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildScrollableCheckboxGroup({required String title, required List<String> options}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        Container(
          height: 250,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Scrollbar(
            child: ListView(
              children: options.map((item) {
                return CheckboxListTile(
                  title: Text(item),
                  value: selectedOptions.contains(item),
                  onChanged: (val) {
                    setState(() {
                      val == true ? selectedOptions.add(item) : selectedOptions.remove(item);
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCheckboxGroup(String title, List<String> options) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        ...options.map((item) {
          return CheckboxListTile(
            title: Text(item),
            value: selectedOptions.contains(item),
            onChanged: (val) {
              setState(() {
                val == true ? selectedOptions.add(item) : selectedOptions.remove(item);
              });
            },
            controlAffinity: ListTileControlAffinity.leading,
          );
        }),
      ],
    );
  }

  Widget _buildRadioGroup(String title, List<String> options) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        ...options.map((item) {
          return RadioListTile<String>(
            title: Text(item),
            value: item,
            groupValue: selectedRadio,
            onChanged: (val) => setState(() => selectedRadio = val),
          );
        }),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton.icon(
      icon: const Icon(Icons.send),
      label: const Text("Submit Request"),
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
      ),
      onPressed: _validateAndSubmit,
    );
  }

  void _validateAndSubmit() {
    if (!_formKey.currentState!.validate()) return;
    if (selectedOptions.isEmpty && selectedRadio == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Please select at least one option")),
      );
      return;
    }

    _storeRequest();
  }

  Future<void> _storeRequest() async {
    try {
      await FirebaseFirestore.instance.collection('requests').doc(phone).set({
        'help_needed': helpType,
        'name': name,
        'mobile_number': phone,
        'address': address,
        'quantity_required': quantity,
        'selected_options': selectedOptions,
        'selected_radio': selectedRadio,
        'timestamp': FieldValue.serverTimestamp(),
        'latitude': 19.9975,
        'longitude': 73.7898,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Request submitted successfully")),
      );

      setState(() {
        helpType = null;
        name = null;
        phone = null;
        address = null;
        quantity = null;
        selectedOptions.clear();
        selectedRadio = null;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Error submitting. Try again.")),
      );
    }
  }

  Widget _bottomNavBar() {
    return BottomNavigationBar(
      selectedItemColor: primary,
      unselectedItemColor: Colors.grey[600],
      backgroundColor: Colors.white,
      elevation: 8,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notifications'),
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.warning_amber_rounded), label: 'Danger'),
      ],
      onTap: (index) {
        if (index == 0) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const Notifications()));
        } else if (index == 1) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
        } else {
          Navigator.push(context, MaterialPageRoute(builder: (_) => DangerPage()));
        }
      },
    );
  }
}

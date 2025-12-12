import 'package:flutter/material.dart';

class NoteForm extends StatefulWidget {
  final Function(String) onAddNote;

  const NoteForm({
    super.key,
    required this.onAddNote,
  });

  @override
  State<NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends State<NoteForm> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  bool _isButtonEnabled = false;
  bool _showError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      widget.onAddNote(_controller.text);
      _controller.clear();
      setState(() {
        _isButtonEnabled = false;
        _showError = false;
      });
    } else {
      setState(() {
        _showError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _controller,
                    decoration: InputDecoration(
                      labelText: 'Note',
                      border: const OutlineInputBorder(),
                      errorText: _showError && _controller.text.isEmpty
                          ? 'Value is required'
                          : null,
                      errorBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.red),
                      ),
                      focusedErrorBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.red, width: 2),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                    ),
                    maxLines: 1,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return '';
                      }
                      return null;
                    },
                    onChanged: (value) {
                      setState(() {
                        _isButtonEnabled = value.trim().isNotEmpty;
                        if (value.isNotEmpty) {
                          _showError = false;
                        }
                      });
                    },
                    onFieldSubmitted: (_) => _isButtonEnabled ? _submitForm() : null,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 56, // Match the height of the TextField
                  child: ElevatedButton(
                    onPressed: _isButtonEnabled ? _submitForm : null,
                    child: const Text('Add'),
                  ),
                ),
              ],
            ),
            if (_showError && _controller.text.isEmpty)
              const Padding(
                padding: EdgeInsets.only(left: 16, top: 4),
                child: Text(
                  'Value is required',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:todo_app/constants/colors.dart';

class TodoInput extends StatefulWidget {
  final Function(String, int) onAdd;
  final String? initialText;
  final int? initialPriority;
  final Function(String, int)? onUpdate;

  const TodoInput({
    Key? key,
    required this.onAdd,
    this.initialText,
    this.initialPriority,
    this.onUpdate,
  }) : super(key: key);

  @override
  State<TodoInput> createState() => _TodoInputState();
}

class _TodoInputState extends State<TodoInput> {
  final TextEditingController _controller = TextEditingController();
  int _selectedPriority = 2;
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.initialText != null) {
      _controller.text = widget.initialText!;
    }
    if (widget.initialPriority != null) {
      _selectedPriority = widget.initialPriority!;
    }
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tdWhite,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.initialText == null ? 'Add New Todo' : 'Edit Todo',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: tdBlack,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Input Field
          TextField(
            controller: _controller,
            focusNode: _focusNode,
            decoration: InputDecoration(
              hintText: 'Enter your todo...',
              hintStyle: const TextStyle(color: tdGrey),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: tdBGColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Priority Selection
          const Text(
            'Priority',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: tdBlack,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildPriorityButton(1, 'High', tdRed),
              const SizedBox(width: 10),
              _buildPriorityButton(2, 'Medium', Colors.orange),
              const SizedBox(width: 10),
              _buildPriorityButton(3, 'Low', tdGreen),
            ],
          ),
          const SizedBox(height: 20),

          // Add/Update Button
          ElevatedButton(
            onPressed: () {
              if (_controller.text.isNotEmpty) {
                if (widget.initialText == null) {
                  widget.onAdd(_controller.text, _selectedPriority);
                } else {
                  widget.onUpdate?.call(_controller.text, _selectedPriority);
                }
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: tdBlue,
              foregroundColor: tdWhite,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              widget.initialText == null ? 'Add Todo' : 'Update Todo',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityButton(int priority, String label, Color color) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedPriority = priority;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: _selectedPriority == priority
                ? color.withOpacity(0.2)
                : Colors.transparent,
            border: Border.all(
              color: _selectedPriority == priority
                  ? color
                  : tdGrey.withOpacity(0.3),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: _selectedPriority == priority
                    ? color
                    : tdGrey,
                fontWeight: _selectedPriority == priority
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
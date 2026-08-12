import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class RichTextEditor extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;

  const RichTextEditor({
    super.key,
    required this.controller,
    this.hintText = 'Start writing your note...',
    this.onChanged,
  });

  @override
  State<RichTextEditor> createState() => _RichTextEditorState();
}

class _RichTextEditorState extends State<RichTextEditor> {
  void _insertFormatting(String prefix, [String suffix = '']) {
    final text = widget.controller.text;
    final selection = widget.controller.selection;

    if (selection.isValid) {
      final start = selection.start;
      final end = selection.end;
      final selectedText = text.substring(start, end);
      final newText = text.replaceRange(start, end, '$prefix$selectedText$suffix');

      widget.controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection(
          baseOffset: start + prefix.length,
          extentOffset: end + prefix.length,
        ),
      );
    } else {
      final newText = '$text$prefix$suffix';
      widget.controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length - suffix.length),
      );
    }

    if (widget.onChanged != null) {
      widget.onChanged!(widget.controller.text);
    }
  }

  void _insertLinePrefix(String linePrefix) {
    final text = widget.controller.text;
    final selection = widget.controller.selection;

    int pos = selection.isValid ? selection.baseOffset : text.length;
    int lineStart = text.lastIndexOf('\n', pos > 0 ? pos - 1 : 0);
    if (lineStart < 0) lineStart = 0;
    if (lineStart > 0) lineStart += 1;

    final newText = text.replaceRange(lineStart, lineStart, linePrefix);
    widget.controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: pos + linePrefix.length),
    );

    if (widget.onChanged != null) {
      widget.onChanged!(widget.controller.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A).withValues(alpha: 0.7) : Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppTheme.darkGlassBorder : AppTheme.lightGlassBorder,
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          // TinyMCE Style Rich Formatting Toolbar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : AppTheme.brandPrimary.withValues(alpha: 0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
              ),
              border: Border(
                bottom: BorderSide(
                  color: isDark ? AppTheme.darkGlassBorder : AppTheme.lightGlassBorder,
                ),
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildToolbarButton(
                    icon: Icons.format_bold_rounded,
                    tooltip: 'Bold',
                    onPressed: () => _insertFormatting('**', '**'),
                  ),
                  _buildToolbarButton(
                    icon: Icons.format_italic_rounded,
                    tooltip: 'Italic',
                    onPressed: () => _insertFormatting('*', '*'),
                  ),
                  _buildToolbarButton(
                    icon: Icons.format_underline_rounded,
                    tooltip: 'Underline',
                    onPressed: () => _insertFormatting('<u>', '</u>'),
                  ),
                  _buildToolbarButton(
                    icon: Icons.strikethrough_s_rounded,
                    tooltip: 'Strikethrough',
                    onPressed: () => _insertFormatting('~~', '~~'),
                  ),
                  const VerticalDivider(width: 12, indent: 6, endIndent: 6),
                  _buildToolbarButton(
                    icon: Icons.title_rounded,
                    tooltip: 'Heading 1',
                    onPressed: () => _insertLinePrefix('# '),
                  ),
                  _buildToolbarButton(
                    icon: Icons.format_size_rounded,
                    tooltip: 'Heading 2',
                    onPressed: () => _insertLinePrefix('## '),
                  ),
                  const VerticalDivider(width: 12, indent: 6, endIndent: 6),
                  _buildToolbarButton(
                    icon: Icons.format_list_bulleted_rounded,
                    tooltip: 'Bullet List',
                    onPressed: () => _insertLinePrefix('- '),
                  ),
                  _buildToolbarButton(
                    icon: Icons.format_list_numbered_rounded,
                    tooltip: 'Numbered List',
                    onPressed: () => _insertLinePrefix('1. '),
                  ),
                  _buildToolbarButton(
                    icon: Icons.format_quote_rounded,
                    tooltip: 'Blockquote',
                    onPressed: () => _insertLinePrefix('> '),
                  ),
                  _buildToolbarButton(
                    icon: Icons.code_rounded,
                    tooltip: 'Code Block',
                    onPressed: () => _insertFormatting('```\n', '\n```'),
                  ),
                  _buildToolbarButton(
                    icon: Icons.link_rounded,
                    tooltip: 'Insert Link',
                    onPressed: () => _insertFormatting('[Link Text](', ')'),
                  ),
                ],
              ),
            ),
          ),

          // Main Text Input Field
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: widget.controller,
              maxLines: null,
              minLines: 12,
              onChanged: widget.onChanged,
              keyboardType: TextInputType.multiline,
              style: TextStyle(
                fontSize: 15,
                height: 1.5,
                color: isDark ? AppTheme.darkTextMain : AppTheme.lightTextMain,
              ),
              decoration: InputDecoration(
                hintText: widget.hintText,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                fillColor: Colors.transparent,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbarButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      icon: Icon(icon, size: 20),
      onPressed: onPressed,
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.all(6),
      constraints: const BoxConstraints(),
    );
  }
}

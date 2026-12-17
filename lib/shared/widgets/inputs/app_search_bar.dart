import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';

class AppSearchBar extends StatefulWidget {
  const AppSearchBar({
    super.key,
    required this.controller,
    this.onChanged,
    this.onSubmitted,
  });
  final TextEditingController controller;
  final ValueChanged<String>? onChanged, onSubmitted;

  @override
  State<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends State<AppSearchBar> {
  final _focus = FocusNode();
  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
  }
  void _changed() => setState(() {});
  @override
  void dispose() {
    _focus.removeListener(_changed);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      borderSide: const BorderSide(color: AppColors.border),
    );
    return AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.standard),
      curve: AppMotion.curve,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        boxShadow: [if (_focus.hasFocus) BoxShadow(color: AppColors.primary.withValues(alpha: 0.20), blurRadius: 14, spreadRadius: 1)],
      ),
      child: TextField(
      focusNode: _focus,
      controller: widget.controller,
      maxLength: 100,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search anime...',
        labelText: 'Search anime',
        floatingLabelBehavior: FloatingLabelBehavior.never,
        counterText: '',
        filled: true,
        fillColor: AppColors.elevatedSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 17,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.highlight, width: 1.5),
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.highlight,
        ),
        suffixIcon: ValueListenableBuilder(
          valueListenable: widget.controller,
          builder: (context, value, child) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    widget.controller.clear();
                    widget.onChanged?.call('');
                  },
                ),
        ),
      ),
      ),
    );
  }
}

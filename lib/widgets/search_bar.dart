import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../utils/app_colors.dart';

class CustomSearchBar extends StatefulWidget {
  final String? currentRoute;

  const CustomSearchBar({super.key, this.currentRoute});

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String _getCurrentRouteName(BuildContext context) {
    if (widget.currentRoute != null) {
      return widget.currentRoute!;
    }

    final route = ModalRoute.of(context);
    if (route == null) return 'home';

    final routeName = route.settings.name;
    if (routeName == null || routeName == '/') return 'home';

    // Convert route names to display names
    switch (routeName) {
      case '/home':
        return 'home';
      case '/research':
        return 'research';
      case '/events':
        return 'events';
      case '/announcements':
        return 'announcements';
      case '/about':
        return 'about';
      default:
        return 'home';
    }
  }

  String _getHintText(String routeName, double maxWidth) {
    String baseHint;

    switch (routeName) {
      case 'research':
        baseHint = 'Search research papers...';
        break;
      case 'events':
        baseHint = 'Search events...';
        break;
      case 'announcements':
        baseHint = 'Search announcements...';
        break;
      case 'about':
        baseHint = 'Search team members...';
        break;
      default:
        baseHint = 'Search research, events, announcements...';
    }

    if (maxWidth > 1200) {
      return baseHint;
    } else if (maxWidth > 900) {
      return 'Search...';
    } else {
      return 'Search...';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            double maxWidth = constraints.maxWidth;
            String routeName = _getCurrentRouteName(context);
            String hintText = _getHintText(routeName, maxWidth);

            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                onChanged: (value) {
                  appState.setSearchQuery(value, pageContext: routeName);
                },
                onSubmitted: (value) {
                  if (value.trim().isNotEmpty) {
                    Navigator.pushNamed(
                      context,
                      '/search',
                      arguments: value.trim(),
                    );
                  }
                },
                decoration: InputDecoration(
                  hintText: hintText,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _controller.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _controller.clear();
                            appState.setSearchQuery('', pageContext: routeName);
                            _focusNode.unfocus();
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).brightness == Brightness.light
                      ? AppColors.gray100
                      : AppColors.gray800,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

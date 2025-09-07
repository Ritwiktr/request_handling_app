import 'package:flutter/material.dart';

class ResponsiveWrapper extends StatelessWidget {
  final Widget child;
  final double? maxWidth;
  final EdgeInsets? padding;

  const ResponsiveWrapper({
    super.key,
    required this.child,
    this.maxWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;

        // Determine if we're on a mobile device
        final isMobile = screenWidth < 600;

        // Calculate responsive padding
        final responsivePadding = padding ??
            EdgeInsets.symmetric(
              horizontal: isMobile ? 16.0 : 24.0,
              vertical: isMobile ? 16.0 : 24.0,
            );

        // Calculate max width for content
        final contentMaxWidth =
            maxWidth ?? (isMobile ? double.infinity : 800.0);

        return Container(
          width: double.infinity,
          height: double.infinity,
          padding: responsivePadding,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: contentMaxWidth,
                maxHeight: screenHeight - (responsivePadding.vertical),
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final int? crossAxisCount;
  final double? childAspectRatio;
  final double? crossAxisSpacing;
  final double? mainAxisSpacing;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.crossAxisCount,
    this.childAspectRatio,
    this.crossAxisSpacing,
    this.mainAxisSpacing,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;

        // Responsive grid configuration
        int responsiveCrossAxisCount;
        if (screenWidth < 600) {
          responsiveCrossAxisCount = 1; // Mobile: 1 column
        } else if (screenWidth < 900) {
          responsiveCrossAxisCount = 2; // Tablet: 2 columns
        } else {
          responsiveCrossAxisCount = 3; // Desktop: 3 columns
        }

        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount ?? responsiveCrossAxisCount,
            childAspectRatio: childAspectRatio ?? 1.5,
            crossAxisSpacing: crossAxisSpacing ?? 16.0,
            mainAxisSpacing: mainAxisSpacing ?? 16.0,
          ),
          itemCount: children.length,
          itemBuilder: (context, index) => children[index],
        );
      },
    );
  }
}

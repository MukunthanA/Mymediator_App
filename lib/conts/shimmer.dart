// shimmer_widgets.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mymediator/conts/app_colors.dart';

/// Base shimmer widget that provides the shimmer animation effect
class ShimmerWidget extends StatefulWidget {
  final Widget child;
  final Duration duration;
  
  const ShimmerWidget({
    Key? key,
    required this.child,
    this.duration = const Duration(milliseconds: 1500),
  }) : super(key: key);

  @override
  State<ShimmerWidget> createState() => _ShimmerWidgetState();
}

class _ShimmerWidgetState extends State<ShimmerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: [
                Colors.grey[300]!.withOpacity(0.6),
                Colors.grey[100]!.withOpacity(0.9),
                Colors.grey[300]!.withOpacity(0.6),
              ],
              stops: [
                _animation.value - 0.3,
                _animation.value,
                _animation.value + 0.3,
              ].map((stop) => stop.clamp(0.0, 1.0)).toList(),
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ).createShader(bounds);
          },
          child: widget.child,
        );
      },
    );
  }
}

/// Basic shimmer container with customizable dimensions and border radius
class ShimmerContainer extends StatelessWidget {
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final Duration duration;

  const ShimmerContainer({
    Key? key,
    this.width,
    this.height,
    this.borderRadius,
    this.duration = const Duration(milliseconds: 1500),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      duration: duration,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: borderRadius ?? BorderRadius.circular(4),
        ),
      ),
    );
  }
}

/// Circular shimmer widget for profile pictures, avatars, etc.
class ShimmerCircle extends StatelessWidget {
  final double diameter;
  final Duration duration;

  const ShimmerCircle({
    Key? key,
    required this.diameter,
    this.duration = const Duration(milliseconds: 1200),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      duration: duration,
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Text shimmer widget for simulating text lines
class ShimmerText extends StatelessWidget {
  final double width;
  final double height;
  final Duration duration;

  const ShimmerText({
    Key? key,
    required this.width,
    this.height = 16,
    this.duration = const Duration(milliseconds: 1200),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ShimmerContainer(
      width: width,
      height: height,
      borderRadius: BorderRadius.circular(4),
      duration: duration,
    );
  }
}

/// Grid shimmer for loading category grids or image galleries
class ShimmerGrid extends StatelessWidget {
  final int itemCount;
  final int crossAxisCount;
  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final double childAspectRatio;
  final Duration duration;

  const ShimmerGrid({
    Key? key,
    this.itemCount = 6,
    this.crossAxisCount = 2,
    this.mainAxisSpacing = 34,
    this.crossAxisSpacing = 12,
    this.childAspectRatio = 0.8,
    this.duration = const Duration(milliseconds: 1500),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: mainAxisSpacing,
        crossAxisSpacing: crossAxisSpacing,
        childAspectRatio: childAspectRatio,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return ShimmerContainer(
          borderRadius: BorderRadius.circular(18.72),
          duration: duration,
        );
      },
    );
  }
}

/// List tile shimmer for simulating list items with avatar and text
class ShimmerListTile extends StatelessWidget {
  final bool hasLeading;
  final bool hasTrailing;
  final Duration duration;

  const ShimmerListTile({
    Key? key,
    this.hasLeading = true,
    this.hasTrailing = false,
    this.duration = const Duration(milliseconds: 1200),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          if (hasLeading) ...[
            ShimmerCircle(diameter: 50, duration: duration),
            const SizedBox(width: 16),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerText(width: 150, height: 16, duration: duration),
                const SizedBox(height: 8),
                ShimmerText(width: 100, height: 12, duration: duration),
              ],
            ),
          ),
          if (hasTrailing) ...[
            const SizedBox(width: 16),
            ShimmerContainer(
              width: 24,
              height: 24,
              borderRadius: BorderRadius.circular(4),
              duration: duration,
            ),
          ],
        ],
      ),
    );
  }
}

/// Profile header shimmer specifically designed for dashboard header
class ShimmerProfileHeader extends StatelessWidget {
  final bool isLargeScreen;
  final Duration duration;

  const ShimmerProfileHeader({
    Key? key,
    this.isLargeScreen = false,
    this.duration = const Duration(milliseconds: 1200),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            // Profile Image Shimmer
            ShimmerCircle(
              diameter: isLargeScreen ? 70.w : 50.w,
              duration: duration,
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name Shimmer
                ShimmerText(
                  width: 100,
                  height: isLargeScreen ? 22 : 18,
                  duration: duration,
                ),
                SizedBox(height: 7.h),
                // Location Shimmer
                Row(
                  children: [
                    ShimmerContainer(
                      width: isLargeScreen ? 16 : 12,
                      height: isLargeScreen ? 16 : 12,
                      borderRadius: BorderRadius.circular(2),
                      duration: duration,
                    ),
                    const SizedBox(width: 4),
                    ShimmerText(
                      width: 150,
                      height: isLargeScreen ? 14 : 12,
                      duration: duration,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        // Notification Icon Shimmer
        ShimmerContainer(
          width: 30,
          height: 30,
          borderRadius: BorderRadius.circular(4),
          duration: duration,
        ),
      ],
    );
  }
}

/// Additional shimmer widgets for common use cases

/// Card shimmer for content cards
class ShimmerCard extends StatelessWidget {
  final double? width;
  final double? height;
  final bool hasImage;
  final bool hasTitle;
  final bool hasSubtitle;
  final Duration duration;

  const ShimmerCard({
    Key? key,
    this.width,
    this.height,
    this.hasImage = true,
    this.hasTitle = true,
    this.hasSubtitle = true,
    this.duration = const Duration(milliseconds: 1300),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasImage) ...[
            ShimmerContainer(
              height: 120,
              borderRadius: BorderRadius.circular(8),
              duration: duration,
            ),
            const SizedBox(height: 12),
          ],
          if (hasTitle) ...[
            ShimmerText(
              width: double.infinity,
              height: 18,
              duration: duration,
            ),
            const SizedBox(height: 8),
          ],
          if (hasSubtitle) ...[
            ShimmerText(
              width: 200,
              height: 14,
              duration: duration,
            ),
          ],
        ],
      ),
    );
  }
  
}

/// Button shimmer
class ShimmerButton extends StatelessWidget {
  final double? width;
  final double height;
  final Duration duration;

  const ShimmerButton({
    Key? key,
    this.width,
    this.height = 48,
    this.duration = const Duration(milliseconds: 1100),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ShimmerContainer(
      width: width,
      height: height,
      borderRadius: BorderRadius.circular(8),
      duration: duration,
    );
  }
}

/// Skeleton loader for horizontal list item (Cars, Bikes, Electronics)
class ProductListItemSkeleton extends StatelessWidget {
  const ProductListItemSkeleton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.41.r),
        border: Border.all(
          color: const Color(0xFFE9E9E9),
          width: 0.84.w,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0x40A1A1A1),
            offset: Offset(0, 1.68.h),
            blurRadius: 3.36.r,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerContainer(
            width: 92.59.w,
            height: 95.48.h,
            borderRadius: BorderRadius.circular(3.62.r),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4.h),
                ShimmerContainer(
                  width: 90.w,
                  height: 18.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 8.h),
                ShimmerContainer(
                  width: 140.w,
                  height: 14.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 8.h),
                ShimmerContainer(
                  width: 110.w,
                  height: 12.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 12.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ShimmerContainer(
                      width: 75.w,
                      height: 11.h,
                      borderRadius: BorderRadius.circular(3.r),
                    ),
                    ShimmerContainer(
                      width: 50.w,
                      height: 11.h,
                      borderRadius: BorderRadius.circular(3.r),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A vertical list of product item skeletons
class ProductListSkeleton extends StatelessWidget {
  final int itemCount;
  final EdgeInsetsGeometry? padding;

  const ProductListSkeleton({
    Key? key,
    this.itemCount = 5,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      padding: padding ?? EdgeInsets.zero,
      itemBuilder: (context, index) => const ProductListItemSkeleton(),
    );
  }
}

/// Skeleton for a single property card in a grid or list
class PropertyItemSkeleton extends StatelessWidget {
  const PropertyItemSkeleton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11.r),
        border: Border.all(color: const Color(0xFFE8E8E8), width: 1.w),
        boxShadow: [
          BoxShadow(
            color: const Color(0x66AEAEAE),
            offset: Offset(0, 2.h),
            blurRadius: 4.r,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(9.97.r),
            child: ShimmerContainer(
              width: double.infinity,
              height: 120.h,
              borderRadius: BorderRadius.zero,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerContainer(
                  width: 80.w,
                  height: 16.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 6.h),
                ShimmerContainer(
                  width: double.infinity,
                  height: 13.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 6.h),
                ShimmerContainer(
                  width: 100.w,
                  height: 11.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Grid skeleton for properties
class PropertyGridSkeleton extends StatelessWidget {
  final int itemCount;
  final int crossAxisCount;

  const PropertyGridSkeleton({
    Key? key,
    this.itemCount = 6,
    this.crossAxisCount = 2,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 0.72,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) => const PropertyItemSkeleton(),
    );
  }
}

/// Single card skeleton for homepage horizontal carousels (Cars, Bikes, Electronics)
class ProductHorizontalCardSkeleton extends StatelessWidget {
  final double width;
  final double height;

  const ProductHorizontalCardSkeleton({
    Key? key,
    this.width = 170,
    this.height = 230,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width.w,
      height: height.h,
      margin: EdgeInsets.only(right: 14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFEBEBEB), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
            child: ShimmerContainer(
              width: double.infinity,
              height: (height * 0.52).h,
              borderRadius: BorderRadius.zero,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(10.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerContainer(
                  width: 80.w,
                  height: 14.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 6.h),
                ShimmerContainer(
                  width: 120.w,
                  height: 13.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 6.h),
                ShimmerContainer(
                  width: 70.w,
                  height: 11.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal list of card skeletons (Homepage Fresh lists)
class ProductHorizontalListSkeleton extends StatelessWidget {
  final double height;
  final int itemCount;

  const ProductHorizontalListSkeleton({
    Key? key,
    this.height = 230,
    this.itemCount = 4,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemBuilder: (context, index) => ProductHorizontalCardSkeleton(height: height),
      ),
    );
  }
}

/// Single card skeleton for homepage popular & recent properties
class HomePropertyItemSkeleton extends StatelessWidget {
  const HomePropertyItemSkeleton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ShimmerContainer(
            width: 100.w,
            height: 100.h,
            borderRadius: BorderRadius.circular(10.r),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerContainer(
                  width: 130.w,
                  height: 16.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 8.h),
                ShimmerContainer(
                  width: 160.w,
                  height: 12.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 6.h),
                ShimmerContainer(
                  width: 100.w,
                  height: 12.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ShimmerContainer(
                      width: 80.w,
                      height: 16.h,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    ShimmerCircle(diameter: 28.r),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// List of homepage property card skeletons
class HomePropertyListSkeleton extends StatelessWidget {
  final int itemCount;

  const HomePropertyListSkeleton({Key? key, this.itemCount = 3}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemBuilder: (context, index) => const HomePropertyItemSkeleton(),
    );
  }
}

/// Full product detail page skeleton
class ProductDetailSkeleton extends StatelessWidget {
  const ProductDetailSkeleton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner / Image carousel
          ShimmerContainer(
            width: double.infinity,
            height: 250.h,
            borderRadius: BorderRadius.zero,
          ),
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Price & Share
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ShimmerContainer(
                      width: 120.w,
                      height: 24.h,
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    ShimmerCircle(diameter: 36.r),
                  ],
                ),
                SizedBox(height: 12.h),
                // Title
                ShimmerContainer(
                  width: 220.w,
                  height: 20.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 8.h),
                // Location & Date
                Row(
                  children: [
                    ShimmerContainer(
                      width: 14.r,
                      height: 14.r,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                    SizedBox(width: 6.w),
                    ShimmerContainer(
                      width: 150.w,
                      height: 14.h,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
                // Overview / Specs
                ShimmerContainer(
                  width: 100.w,
                  height: 16.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 12.h),
                Container(
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: const Color(0xFFEEEEEE)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ShimmerContainer(width: 80.w, height: 14.h, borderRadius: BorderRadius.circular(4.r)),
                          ShimmerContainer(width: 90.w, height: 14.h, borderRadius: BorderRadius.circular(4.r)),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ShimmerContainer(width: 80.w, height: 14.h, borderRadius: BorderRadius.circular(4.r)),
                          ShimmerContainer(width: 90.w, height: 14.h, borderRadius: BorderRadius.circular(4.r)),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ShimmerContainer(width: 80.w, height: 14.h, borderRadius: BorderRadius.circular(4.r)),
                          ShimmerContainer(width: 90.w, height: 14.h, borderRadius: BorderRadius.circular(4.r)),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
                // Description
                ShimmerContainer(
                  width: 120.w,
                  height: 16.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 10.h),
                ShimmerContainer(
                  width: double.infinity,
                  height: 14.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 6.h),
                ShimmerContainer(
                  width: double.infinity,
                  height: 14.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 6.h),
                ShimmerContainer(
                  width: 200.w,
                  height: 14.h,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                SizedBox(height: 24.h),
                // Seller profile card
                Container(
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: const Color(0xFFEEEEEE)),
                  ),
                  child: Row(
                    children: [
                      ShimmerCircle(diameter: 48.r),
                      SizedBox(width: 12.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShimmerContainer(width: 110.w, height: 14.h, borderRadius: BorderRadius.circular(4.r)),
                          SizedBox(height: 6.h),
                          ShimmerContainer(width: 80.w, height: 12.h, borderRadius: BorderRadius.circular(4.r)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton for a single enquiry card in enquiry list
class EnquiryCardSkeleton extends StatelessWidget {
  const EnquiryCardSkeleton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: const Color(0xFFE8E8E8),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66AEAEAE),
            offset: Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerContainer(
              width: 85.w,
              height: 80.h,
              borderRadius: BorderRadius.circular(10),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerContainer(
                    width: 130.w,
                    height: 16.h,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  SizedBox(height: 8.h),
                  ShimmerContainer(
                    width: 90.w,
                    height: 12.h,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  SizedBox(height: 14.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ShimmerContainer(
                        width: 65.w,
                        height: 16.h,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      ShimmerContainer(
                        width: 75.w,
                        height: 14.h,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton for enquiry list view
class EnquiryListSkeleton extends StatelessWidget {
  final int itemCount;
  final double? width;
  const EnquiryListSkeleton({Key? key, this.itemCount = 4, this.width}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? MediaQuery.of(context).size.width * 0.9,
      child: Column(
        children: List.generate(
          itemCount,
          (index) => const EnquiryCardSkeleton(),
        ),
      ),
    );
  }
}




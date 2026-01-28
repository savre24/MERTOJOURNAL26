import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:share_plus/share_plus.dart';
import '../models/post_model.dart';

class FeaturedPostCard extends StatelessWidget {
  final Post post;
  final String label;
  final VoidCallback onTap;

  const FeaturedPostCard({super.key, required this.post, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title for section with decoration
            Row(
              children: [
                Container(
                  width: 4,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.blue[900], // Or a dynamic color
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  label.toUpperCase(), 
                  style: GoogleFonts.notoSansMalayalam(
                    fontSize: 14, 
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[900],
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Title
            Html(
              data: post.title,
              style: {
                "body": Style(
                  margin: Margins.zero,
                  padding: HtmlPaddings.zero,
                  fontSize: FontSize(20.0),
                  fontWeight: FontWeight.bold,
                  fontFamily: GoogleFonts.notoSansMalayalam().fontFamily,
                  lineHeight: LineHeight(1.2),
                ),
              },
            ),
             const SizedBox(height: 8),
             // Category
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 Text(
                   post.categoryName,
                   style: GoogleFonts.notoSansMalayalam(
                     fontSize: 12,
                     color: Colors.blue[800],
                     fontWeight: FontWeight.w600
                   ),
                 ),
                 Row(
                   children: [
                     const Icon(Icons.bookmark_border, size: 20, color: Colors.grey),
                     const SizedBox(width: 12),
                     InkWell(
                       onTap: () {
                         Share.share('${post.title}\n${post.link}');
                       },
                       child: const Icon(Icons.share, size: 20, color: Colors.grey),
                     ),
                   ],
                 ),
               ],
             ),
            const SizedBox(height: 12),
             if (post.featuredImageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: CachedNetworkImage(
                  imageUrl: post.featuredImageUrl!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(color: Colors.grey[200], height: 200),
                  errorWidget: (context, url, error) => const SizedBox.shrink(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

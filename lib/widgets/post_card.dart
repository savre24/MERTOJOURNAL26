import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import '../models/post_model.dart';

class PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback onTap;

  const PostCard({super.key, required this.post, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text Content (Left)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Html(
                    data: post.title,
                    style: {
                      "body": Style(
                        margin: Margins.zero,
                        padding: HtmlPaddings.zero,
                        fontSize: FontSize(16.0),
                        fontWeight: FontWeight.w500,
                        fontFamily: GoogleFonts.notoSansMalayalam().fontFamily,
                        maxLines: 3,
                        textOverflow: TextOverflow.ellipsis,
                      ),
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                         post.categoryName,
                         style: GoogleFonts.notoSansMalayalam(
                           fontSize: 11,
                           color: Colors.blue[800],
                           fontWeight: FontWeight.w600
                         ),
                       ),
                       Row(
                         children: [
                           const Icon(Icons.bookmark_border, size: 18, color: Colors.grey),
                           const SizedBox(width: 12),
                           InkWell(
                             onTap: () {
                               Share.share('${post.title}\n${post.link}');
                             },
                             child: const Icon(Icons.share, size: 18, color: Colors.grey),
                           ),
                         ],
                       ),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Image (Right)
            if (post.featuredImageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(6.0),
                child: CachedNetworkImage(
                  imageUrl: post.featuredImageUrl!,
                  height: 80,
                  width: 80,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(color: Colors.grey[200]),
                  errorWidget: (context, url, error) => Container(color: Colors.grey[200]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

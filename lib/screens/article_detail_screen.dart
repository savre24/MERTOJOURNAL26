import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/post_model.dart';
import '../services/ad_service.dart';

class ArticleDetailScreen extends StatelessWidget {
  final Post post;

  const ArticleDetailScreen({super.key, required this.post});

  void _shareArticle() {
    Share.share('Check out this article: ${post.title} \n ${post.link}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('News Detail'), // Optionally truncate title
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareArticle,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            if (post.featuredImageUrl != null)
              CachedNetworkImage(
                imageUrl: post.featuredImageUrl!,
                width: double.infinity,
                height: 250,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(color: Colors.grey[300], height: 250),
                errorWidget: (context, url, error) => const SizedBox.shrink(),
              ),
            
            const SizedBox(height: 16),
            // Ad after Image
            Container(
              alignment: Alignment.center,
              child: AdService.instance.getBannerAdWidget(),
            ),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Html(
                    data: "<h1>${post.title}</h1>",
                     style: {
                      "h1": Style(
                        fontSize: FontSize(24.0),
                        fontWeight: FontWeight.bold,
                        margin: Margins.only(bottom: 8),
                      ),
                    },
                  ),
                   Row(
                    children: [
                      const Icon(Icons.person, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(post.authorName, style: const TextStyle(color: Colors.grey)),
                      const Spacer(), // Use Spacer to push date/share to right or keep compact
                      const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(post.date.substring(0, 10), style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ..._buildContentWithAd(context, post.content),

                  // Ad at Bottom
                  Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.only(top: 20),
                    child: AdService.instance.getBannerAdWidget(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildContentWithAd(BuildContext context, String htmlContent) {
    // 1. Split by Paragraph
    List<String> paragraphs = htmlContent.split('</p>');
    
    // If less than 2 paragraphs, just show content + ad at bottom
    if (paragraphs.length <= 2) {
      return [
        Html(
          data: htmlContent,
          style: {
            "body": Style(fontSize: FontSize(16.0), lineHeight: LineHeight(1.6)),
             "img": Style(width: Width(100, Unit.percent), height: Height.auto()),
          },
          onLinkTap: (url, _, __) {
            if (url != null) launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
          },
        ),
        // Ad Banner
        Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: AdService.instance.getBannerAdWidget(),
        ),
      ];
    }

    // 2. Insert Ad after 2nd paragraph (index 0, 1)
    // Reconstruct first part
    String firstPart = paragraphs.sublist(0, 2).join('</p>') + '</p>';
    String secondPart = paragraphs.sublist(2).join('</p>'); // Remainder

    return [
       Html(
        data: firstPart,
        style: {
          "body": Style(fontSize: FontSize(16.0), lineHeight: LineHeight(1.6)),
           "img": Style(width: Width(100, Unit.percent), height: Height.auto()),
        },
        onLinkTap: (url, _, __) {
          if (url != null) launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
        },
      ),
      // Ad Banner
      Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: AdService.instance.getBannerAdWidget(),
      ),
       Html(
        data: secondPart,
        style: {
           "body": Style(
             margin: Margins.zero, // Remove top margin for continuity
             padding: HtmlPaddings.zero,
             fontSize: FontSize(16.0), 
             lineHeight: LineHeight(1.6)
           ),
           "img": Style(width: Width(100, Unit.percent), height: Height.auto()),
        },
        onLinkTap: (url, _, __) {
          if (url != null) launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
        },
      ),
    ];
  }
}

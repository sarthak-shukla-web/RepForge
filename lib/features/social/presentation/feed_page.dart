import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';


class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _posts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPosts();
  }

  Future<void> _fetchPosts() async {
    try {
      final data = await _supabase.from('posts').select().order('created_at', ascending: false).limit(20);
      if (mounted) setState(() => _posts = List<Map<String, dynamic>>.from(data));
    } catch (e) {
      // Handle error
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community'),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.add_a_photo)),
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : ListView.builder(
            itemCount: _posts.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final post = _posts[index];
              return _buildPostCard(post, index);
            },
          ),
    );
  }

  Widget _buildPostCard(Map<String, dynamic> post, int index) {
    if (index % 5 == 0 && index != 0) {
      // Logic for Ad placeholder
      return Column(
        children: [
          Container(
            height: 100,
            margin: const EdgeInsets.only(bottom: 16),
            color: Colors.amber, 
            child: const Center(child: Text('ADMOB BANNER AD PLACEHOLDER', style: TextStyle(color: Colors.black))),
          ),
          _postContent(post),
        ],
      );
    }
    return _postContent(post);
  }

  Widget _postContent(Map<String, dynamic> post) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (post['image_url'] != null)
            CachedNetworkImage(
              imageUrl: post['image_url'],
              height: 250,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(color: Colors.grey[900]),
            ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(post['caption'] ?? '', style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.favorite_border, size: 20, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text('${post['likes_count']}'),
                    const SizedBox(width: 16),
                    const Icon(Icons.comment, size: 20, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text('${post['comments_count']}'),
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

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants.dart';
import '../../../models/article.dart';
import '../../../providers/article_providers.dart';

class ArticleEditorModal extends ConsumerStatefulWidget {
  final Article? initialArticle;

  const ArticleEditorModal({super.key, this.initialArticle});

  static Future<void> show(BuildContext context, {Article? article}) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => ArticleEditorModal(initialArticle: article),
    );
  }

  @override
  ConsumerState<ArticleEditorModal> createState() => _ArticleEditorModalState();
}

class _ArticleEditorModalState extends ConsumerState<ArticleEditorModal> {
  final _formKey = GlobalKey<FormState>();

  late bool _isLinkOnly;
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late TextEditingController _contentController;
  late TextEditingController _urlController;
  late TextEditingController _sourceDomainController;
  late TextEditingController _imageUrlController;
  late TextEditingController _authorController;
  late TextEditingController _readTimeController;
  late TextEditingController _cveController;
  late TextEditingController _tagsController;

  late String _category;
  late String _severity;
  late bool _isPublished;
  bool _isFetchingUrl = false;
  String? _fetchError;

  final List<String> _categories = [
    'Threat Intel',
    'Zero-Day Research',
    'Cloud Security',
    'Vulnerabilities',
    'Incident Response',
    'Compliance & Governance',
  ];

  final List<String> _severities = [
    'Critical',
    'High',
    'Medium',
    'Low',
    'Info',
  ];

  final List<String> _presetImages = [
    'assets/images/0.png',
    'assets/images/1.png',
    'assets/images/2.png',
    'assets/images/recent_1.png',
    'assets/images/recent_2.png',
  ];

  @override
  void initState() {
    super.initState();
    final a = widget.initialArticle;
    _isLinkOnly = a?.isLinkOnly ?? false;
    _titleController = TextEditingController(text: a?.title ?? '');
    _descController = TextEditingController(text: a?.description ?? '');
    _contentController = TextEditingController(text: a?.content ?? '');
    _urlController = TextEditingController(text: a?.sourceUrl ?? '');
    _sourceDomainController = TextEditingController(text: a?.sourceDomain ?? '');
    _imageUrlController = TextEditingController(text: a?.image ?? 'assets/images/0.png');
    _authorController = TextEditingController(text: a?.author ?? 'CyberSec Intelligence');
    _readTimeController = TextEditingController(text: a?.readTime ?? '5 min read');
    _cveController = TextEditingController(text: a?.cveId ?? '');
    _tagsController = TextEditingController(text: a?.tags.join(', ') ?? 'CyberSecurity, Advisory');
    _category = (a != null && _categories.contains(a.category)) ? a.category : 'Threat Intel';
    _severity = (a != null && a.severity != null && _severities.contains(a.severity))
        ? a.severity!
        : 'High';
    _isPublished = a?.isPublished ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _contentController.dispose();
    _urlController.dispose();
    _sourceDomainController.dispose();
    _imageUrlController.dispose();
    _authorController.dispose();
    _readTimeController.dispose();
    _cveController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _fetchLinkMetadata() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      setState(() => _fetchError = 'Please enter a valid URL first.');
      return;
    }

    setState(() {
      _isFetchingUrl = true;
      _fetchError = null;
    });

    try {
      final scraper = ref.read(urlMetadataServiceProvider);
      final metadata = await scraper.fetchMetadata(url);

      setState(() {
        if (_titleController.text.trim().isEmpty || widget.initialArticle == null) {
          _titleController.text = metadata.title;
        }
        if (_descController.text.trim().isEmpty || widget.initialArticle == null) {
          _descController.text = metadata.description;
        }
        _sourceDomainController.text = metadata.domain;
        if (metadata.imageUrl != null && metadata.imageUrl!.isNotEmpty) {
          _imageUrlController.text = metadata.imageUrl!;
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: kPrimaryEmerald,
            content: Text('Auto-fetched metadata from ${metadata.domain}!'),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _fetchError = 'Could not scrape metadata. You can enter details manually.';
      });
    } finally {
      if (mounted) {
        setState(() => _isFetchingUrl = false);
      }
    }
  }

  void _insertMarkdownTemplate() {
    const template = '''### Executive Summary
Brief summary of the threat landscape and impacted assets.

### Vulnerability Analysis
Technical breakdown of root cause, attack vector, and exploitation conditions.

### Indicators of Compromise (IOCs)
- **SHA256**: `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`
- **C2 Domain**: `threat-c2.example-infra.org`

### Mitigations & Action Items
1. Apply vendor security patch immediately.
2. Restrict external network ingress to perimeter management ports.''';

    setState(() {
      _contentController.text = template;
    });
  }

  void _saveArticle() {
    if (!_formKey.currentState!.validate()) return;

    final tags = _tagsController.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    final isEdit = widget.initialArticle != null;
    final now = DateTime.now();
    final dateString =
        '${now.day} ${_monthName(now.month)} ${now.year}';

    final article = Article(
      id: isEdit ? widget.initialArticle!.id : 'cyber-${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      content: _contentController.text.trim(),
      image: _imageUrlController.text.trim().isEmpty
          ? 'assets/images/0.png'
          : _imageUrlController.text.trim(),
      category: _category,
      date: isEdit ? widget.initialArticle!.date : dateString,
      author: _authorController.text.trim(),
      readTime: _readTimeController.text.trim(),
      isLinkOnly: _isLinkOnly,
      sourceUrl: _isLinkOnly ? _urlController.text.trim() : null,
      sourceDomain: _isLinkOnly ? _sourceDomainController.text.trim() : null,
      isPublished: _isPublished,
      tags: tags,
      likes: widget.initialArticle?.likes ?? 0,
      cveId: _cveController.text.trim().isEmpty ? null : _cveController.text.trim(),
      severity: _severity,
    );

    if (isEdit) {
      ref.read(articlesNotifierProvider.notifier).updateArticle(article);
    } else {
      ref.read(articlesNotifierProvider.notifier).addArticle(article);
    }

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: kPrimaryEmerald,
        content: Text(
          isEdit ? 'Advisory updated successfully!' : 'New advisory published/saved!',
        ),
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initialArticle != null;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: Container(
        width: 860,
        constraints: const BoxConstraints(maxHeight: 780),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 25,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            // Top Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: const BoxDecoration(
                color: kDarkBlackColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  Icon(
                    isEdit ? Icons.edit_note : Icons.add_circle_outline,
                    color: kPrimaryCyan,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    isEdit ? 'EDIT CYBER ADVISORY' : 'CREATE CYBER ADVISORY',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white70),
                  ),
                ],
              ),
            ),

            // Form Body
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    // Article Format Selector
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: kBgColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _isLinkOnly = false),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: !_isLinkOnly ? Colors.white : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: !_isLinkOnly
                                      ? [const BoxShadow(color: Colors.black12, blurRadius: 4)]
                                      : null,
                                ),
                                alignment: Alignment.center,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.article_outlined,
                                      size: 18,
                                      color: !_isLinkOnly ? kPrimaryColor : kBodyTextColor,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Hand-Formatted Article',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: !_isLinkOnly ? kDarkBlackColor : kBodyTextColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _isLinkOnly = true),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: _isLinkOnly ? Colors.white : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: _isLinkOnly
                                      ? [const BoxShadow(color: Colors.black12, blurRadius: 4)]
                                      : null,
                                ),
                                alignment: Alignment.center,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.link,
                                      size: 18,
                                      color: _isLinkOnly ? kPrimaryColor : kBodyTextColor,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Auto-Fetched Link Article',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: _isLinkOnly ? kDarkBlackColor : kBodyTextColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // If Link Mode: Auto Fetch Card
                    if (_isLinkOnly) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          border: Border.all(color: const Color(0xFFBBF7D0)),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.bolt, color: kPrimaryEmerald, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Link Auto-Metadata Scraper',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF166534),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Paste an external cybersecurity URL (e.g. CISA alert, CVE tracker, BleepingComputer, HackerNews). We will auto-extract the preview image, title, and synopsis.',
                              style: TextStyle(fontSize: 12.5, color: Color(0xFF374151)),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _urlController,
                                    decoration: InputDecoration(
                                      hintText: 'https://www.bleepingcomputer.com/...',
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                                      ),
                                    ),
                                    validator: (val) {
                                      if (_isLinkOnly && (val == null || val.trim().isEmpty)) {
                                        return 'Please provide article URL';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                ElevatedButton.icon(
                                  onPressed: _isFetchingUrl ? null : _fetchLinkMetadata,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: kDarkBlackColor,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 18, vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  icon: _isFetchingUrl
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(Icons.download, size: 18),
                                  label: Text(_isFetchingUrl ? 'Fetching...' : 'Auto-Fetch'),
                                ),
                              ],
                            ),
                            if (_fetchError != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                _fetchError!,
                                style: const TextStyle(color: kSeverityCritical, fontSize: 12),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],

                    // Title
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Article Title *',
                        hintText: 'e.g. Exploiting Remote Memory Corruption in OpenSSL',
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) =>
                          (val == null || val.trim().isEmpty) ? 'Title is required' : null,
                    ),
                    const SizedBox(height: 16),

                    // Excerpt / Description
                    TextFormField(
                      controller: _descController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Description / Excerpt *',
                        hintText: 'Brief summary of the threat advisory for the card preview...',
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) =>
                          (val == null || val.trim().isEmpty) ? 'Description is required' : null,
                    ),
                    const SizedBox(height: 16),

                    // Metadata row: Category, Severity, CVE
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _category,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                              border: OutlineInputBorder(),
                            ),
                            items: _categories
                                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                .toList(),
                            onChanged: (val) => setState(() => _category = val!),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _severity,
                            decoration: const InputDecoration(
                              labelText: 'Severity',
                              border: OutlineInputBorder(),
                            ),
                            items: _severities
                                .map((s) => DropdownMenuItem(
                                      value: s,
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 10,
                                            height: 10,
                                            decoration: BoxDecoration(
                                              color: getSeverityColor(s),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(s),
                                        ],
                                      ),
                                    ))
                                .toList(),
                            onChanged: (val) => setState(() => _severity = val!),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _cveController,
                            decoration: const InputDecoration(
                              labelText: 'CVE ID (Optional)',
                              hintText: 'CVE-2026-9042',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Author, Read Time, Tags
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _authorController,
                            decoration: const InputDecoration(
                              labelText: 'Author / Unit',
                              hintText: 'SecOps Threat Desk',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _readTimeController,
                            decoration: const InputDecoration(
                              labelText: 'Estimated Read Time',
                              hintText: '5 min read',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Tags
                    TextFormField(
                      controller: _tagsController,
                      decoration: const InputDecoration(
                        labelText: 'Tags (comma separated)',
                        hintText: 'Zero-Day, Exploit, Ransomware, Patching',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Image URL & Presets
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: _imageUrlController,
                          decoration: const InputDecoration(
                            labelText: 'Thumbnail Image (URL or Asset Path)',
                            hintText: 'assets/images/0.png or https://images.unsplash.com/...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Quick presets:',
                          style: TextStyle(fontSize: 12, color: kBodyTextColor),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          children: _presetImages.map((path) {
                            final isSelected = _imageUrlController.text == path;
                            return ChoiceChip(
                              label: Text(path.split('/').last),
                              selected: isSelected,
                              selectedColor: kPrimaryColor.withValues(alpha: 0.15),
                              onSelected: (_) => setState(() {
                                _imageUrlController.text = path;
                              }),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Full Content (If Hand-Formatted)
                    if (!_isLinkOnly) ...[
                      Row(
                        children: [
                          const Text(
                            'Formatted Body / Full Report',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: kDarkBlackColor,
                            ),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: _insertMarkdownTemplate,
                            icon: const Icon(Icons.code, size: 16),
                            label: const Text('Insert Advisory Template'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _contentController,
                        maxLines: 12,
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                        decoration: const InputDecoration(
                          hintText:
                              'Write full cybersecurity writeup. Use markdown headers (###), code blocks (```bash), IOC bullet points...',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Color(0xFFF9FAFB),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Publishing Status Switch
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: _isPublished
                            ? kPrimaryEmerald.withValues(alpha: 0.1)
                            : Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _isPublished
                              ? kPrimaryEmerald.withValues(alpha: 0.3)
                              : Colors.orange.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _isPublished ? Icons.check_circle : Icons.edit_attributes,
                            color: _isPublished ? kPrimaryEmerald : Colors.orange,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _isPublished ? 'Published Status: LIVE' : 'Status: DRAFT',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _isPublished ? kPrimaryEmerald : Colors.orange,
                                  ),
                                ),
                                Text(
                                  _isPublished
                                      ? 'Article will be visible immediately to all public readers.'
                                      : 'Saved as draft. Only visible inside the Admin Portal.',
                                  style: const TextStyle(fontSize: 12, color: kBodyTextColor),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _isPublished,
                            activeThumbColor: kPrimaryEmerald,
                            onChanged: (val) => setState(() => _isPublished = val),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Actions Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: const BoxDecoration(
                color: Color(0xFFF9FAFB),
                border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    ),
                    child: const Text('Cancel'),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _saveArticle,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.check, size: 18),
                    label: Text(
                      isEdit ? 'Update Advisory' : 'Publish Advisory',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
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

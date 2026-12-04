import 'package:flutter_test/flutter_test.dart';
import 'package:flog/models/article.dart';

void main() {
  group('Article Model Tests', () {
    test('Serializes to and from Map for NoSQL database storage', () {
      const article = Article(
        id: 'cyber-test-1',
        title: 'Buffer Overflow in LibCrypto',
        description: 'Heap corruption flaw in legacy cryptographic parsing routine.',
        content: '### Root Cause\nOff-by-one error during ASN.1 parsing.',
        image: 'assets/images/1.png',
        category: 'Vulnerabilities',
        date: '26 Sep 2026',
        author: 'OffSec Research',
        readTime: '7 min read',
        isLinkOnly: false,
        isPublished: true,
        tags: ['CVE', 'Memory Corruption'],
        likes: 15,
        cveId: 'CVE-2026-9999',
        severity: 'Critical',
      );

      final map = article.toMap();
      final restored = Article.fromMap(map);

      expect(restored.id, equals('cyber-test-1'));
      expect(restored.title, equals('Buffer Overflow in LibCrypto'));
      expect(restored.isLinkOnly, isFalse);
      expect(restored.isPublished, isTrue);
      expect(restored.tags, contains('CVE'));
      expect(restored.cveId, equals('CVE-2026-9999'));
      expect(restored.severity, equals('Critical'));
      expect(restored.likes, equals(15));
    });

    test('Link-only article supports external URL and domain', () {
      const linkArticle = Article(
        id: 'link-001',
        title: 'CISA Alert AA26-001A',
        description: 'Malicious cyber actors exploiting default credentials.',
        image: 'assets/images/0.png',
        category: 'Threat Intel',
        date: '24 Sep 2026',
        isLinkOnly: true,
        sourceUrl: 'https://www.cisa.gov/advisories/aa26-001a',
        sourceDomain: 'cisa.gov',
        isPublished: true,
      );

      final map = linkArticle.toMap();
      final restored = Article.fromMap(map);

      expect(restored.isLinkOnly, isTrue);
      expect(restored.sourceUrl, equals('https://www.cisa.gov/advisories/aa26-001a'));
      expect(restored.sourceDomain, equals('cisa.gov'));
    });

    test('copyWith produces modified copy while preserving immutable values', () {
      const original = Article(
        id: 'art-1',
        title: 'Initial Title',
        description: 'Desc',
        image: 'img.png',
        category: 'Cloud Security',
        date: 'Today',
        isPublished: false,
      );

      final published = original.copyWith(isPublished: true, title: 'Updated Title');
      expect(published.id, equals('art-1'));
      expect(published.title, equals('Updated Title'));
      expect(published.isPublished, isTrue);
      expect(original.isPublished, isFalse);
    });
  });
}

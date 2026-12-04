import 'package:flutter/material.dart';

// Brand & Theme Colors
const kPrimaryColor = Color(0xFFFF3B1D);
const kPrimaryCyan = Color(0xFF00E5FF);
const kPrimaryEmerald = Color(0xFF10B981);
const kDarkBlackColor = Color(0xFF0B0F19);
const kCardBgColor = Color(0xFFFFFFFF);
const kBgColor = Color(0xFFF3F4F6);
const kBodyTextColor = Color(0xFF4B5563);
const kMutedTextColor = Color(0xFF9CA3AF);
const kBorderColor = Color(0xFFE5E7EB);

// Cyber Severity Indicators
const kSeverityCritical = Color(0xFFEF4444);
const kSeverityHigh = Color(0xFFF97316);
const kSeverityMedium = Color(0xFFF59E0B);
const kSeverityLow = Color(0xFF3B82F6);
const kSeverityInfo = Color(0xFF6B7280);

// Layout & Animation
const kDefaultPadding = 20.0;
const kMaxWidth = 1240.0;
const kDefaultDuration = Duration(milliseconds: 250);

Color getSeverityColor(String? severity) {
  switch (severity?.toLowerCase()) {
    case 'critical':
      return kSeverityCritical;
    case 'high':
      return kSeverityHigh;
    case 'medium':
      return kSeverityMedium;
    case 'low':
      return kSeverityLow;
    default:
      return kSeverityInfo;
  }
}

import 'package:material_ui/material_ui.dart';

import '../domain/bill_draft.dart';

/// Sizes, opacities and durations of the outings module (designed at
/// 360×800). Colors come from `AppTokens` and `UserPalette`; radii 12, 16
/// and 24 are `radiusCard`, `radiusPanel` and `radiusDialog`.
abstract final class OutingsMetrics {
  // Wide screens (≥ AppBreakpoints.wide) scale the type about 7 %.
  static const double wideTypeScale = 1.07;

  // Header of the list
  static const double headerTopGap = 8;
  static const double headerHeight = 48;
  static const double titleSize = 28;
  static const double titleLineHeight = 34;
  static const double titleCollapsedSize = 20;
  static const double titleCollapsedLineHeight = 26;
  static const double titleCollapsedHeight = 32;
  static const double titleLetterSpacing = -0.01;
  static const double subSize = 14;
  static const double subLineHeight = 20;
  static const double roundButton = 44;
  static const double roundButtonBorder = 1;
  static const double roundButtonFill = 0.06;
  static const double roundButtonStroke = 0.12;
  static const double roundButtonIcon = 22;
  static const double listTop = 128;

  // Outing card
  static const double cardPadding = 16;
  static const double cardGap = 12;
  static const double cardSpacing = 8;
  static const double cover = 48;
  static const double coverIcon = 22;
  static const double nameSize = 16;
  static const double nameLineHeight = 22;
  static const double metaSize = 13;
  static const double metaLineHeight = 18;
  static const double pendingAvatar = 24;
  static const double pendingAvatarOverlap = 6;
  static const double pendingAvatarRing = 2;
  static const int maxPendingAvatars = 3;
  static const double progressHeight = 4;
  static const double captionSize = 12;
  static const double captionLineHeight = 16;
  static const double chipPaddingV = 4;
  static const double chipPaddingH = 10;
  static const double semanticTint = 0.12;
  static const double neutralTint = 0.08;

  // Closed section
  static const double closedRowHeight = 64;
  static const double closedCover = 40;
  static const double closedOpacity = 0.8;
  static const double toggleCircle = 40;
  static const double toggleIcon = 20;
  static const double chevron = 24;
  static const double rowTitleSize = 15;
  static const double rowTitleLineHeight = 20;

  // Empty
  static const double emptyIcon = 56;
  static const double emptyIconSize = 28;
  static const double emptyTitleSize = 22;
  static const double emptyTitleLineHeight = 28;
  static const double emptyBodySize = 16;
  static const double emptyBodyLineHeight = 24;
  static const double emptyTop = 300;

  // Form
  /// Below the status bar (100 dp from the top at 360×800).
  static const double formTitleTop = 76;
  static const double formFieldsGap = 18;
  static const double formTitleSize = 28;
  static const double formTitleLineHeight = 34;
  static const double formBarTitleSize = 18;
  static const double formBarTitleLineHeight = 24;
  static const double formBarHeight = 64;
  static const double closeButton = 48;
  static const double fieldGap = 12;
  static const double descriptionMinHeight = 80;
  static const double totalFieldHeight = 72;
  static const double totalSize = 24;
  static const double totalLineHeight = 30;
  static const double fieldHeight = 56;
  static const int totalFlex = 14;
  static const int dateFlex = 10;
  static const int nameMax = BillDraft.nameMax;
  static const int nameMin = BillDraft.nameMin;
  static const int descriptionMax = BillDraft.descriptionMax;
  static const int noteMax = 40;
  static const double payerRowHeight = 64;
  static const double payerAvatar = 40;
  static const double payerStackOverlap = 12;
  static const double participantMinHeight = 56;
  static const double participantAvatar = 32;
  static const double participantDividerInset = 96;
  static const double participantNameSize = 15;
  static const double participantNameLineHeight = 20;
  static const double checkboxBorder = 2;
  static const int unitsMax = BillDraft.unitsMax;
  static const double unitsIcon = 18;
  static const double unitsValueWidth = 28;
  // The stepper goes under the name (there is no room beside the share at
  // 360 dp); its buttons are smaller than [touchTarget] to keep the row low.
  static const double unitsButton = 40;
  static const double unitsInset =
      participantDividerInset - (unitsButton - unitsIcon) / 2;
  static const double amountButtonHeight = 36;
  static const double amountButtonPaddingH = 10;
  static const double amountButtonRadius = 8;
  static const double editedBorder = 1.5;
  static const double uncheckedOpacity = 0.6;
  static const double editedChipPaddingH = 8;
  static const double editedChipPaddingV = 1;
  static const double bottomBarTop = 12;
  static const double bottomBarBottom = 40;
  static const double summarySize = 13;
  static const double summaryLineHeight = 18;
  static const double scrollTitleAfter = 60;

  // Who paid
  static const double toggleHeight = 44;
  static const double toggleInset = 4;
  static const double payerOptionHeight = 56;
  static const double payerAmountWidth = 112;
  static const double payerAmountHeight = 40;
  static const double sumBarHeight = 4;
  static const double radio = 20;
  static const double radioDot = 10;
  static const double focusBorder = 1.5;

  // Photos
  static const double thumbBorder = 1.5;
  static const double counterMin = 20;
  static const double counterRing = 2;
  static const double thumbStartScale = 0.6;
  static const double counterPop = 1.15;
  static const double photoTileHeight = 120;
  static const double photoRemoveButton = 32;
  static const double photoRemoveOpacity = 0.72;
  static const double dashedBorder = 1.5;
  static const double photoLabelPaddingH = 8;
  static const double photoLabelPaddingV = 2;
  static const Duration thumbMorph = Duration(milliseconds: 250);
  static const Duration thumbEntry = Duration(milliseconds: 300);
  static const Duration counterPopDuration = Duration(milliseconds: 200);

  // Price editor
  static const double railWidth = 72;
  static const double railAvatar = 40;
  static const double railRing = 3;
  static const double railBadge = 18;
  static const double railGap = 12;
  static const double markStroke = 2;
  static const double markFill = 0.14;
  static const double markLabelHeight = 20;
  static const double markLabelPaddingH = 6;
  static const double markLabelRadius = 6;
  static const double minMarkSide = 14;
  static const double editorMaxScale = 6;
  static const double hintPaddingV = 8;
  static const double viewerLegendDot = 10;

  // Detail
  static const double backSize = 48;
  static const double backLeft = 4;
  static const double detailHeaderTop = 72;
  static const double detailCover = 64;
  static const double detailCoverIcon = 28;
  static const double detailHeaderGap = 16;
  static const double detailNameSize = 22;
  static const double detailNameLineHeight = 28;
  static const double detailSubSize = 14;
  static const double detailSubLineHeight = 20;
  static const int descriptionLines = 2;
  static const double summaryPadding = 20;
  static const double totalAmountSize = 32;
  static const double totalAmountLineHeight = 40;
  static const double detailProgressHeight = 6;
  static const double sectionGap = 24;
  static const double personAvatar = 40;
  static const double personRowMinHeight = 64;
  static const double personRowPaddingV = 12;
  static const double personRowPaddingH = 16;
  static const double personRowGap = 12;
  static const double personDividerInset = 68;
  static const double paidOpacity = 0.85;
  static const double checkIcon = 14;
  static const double actionBarTop = 24;
  static const double actionBarBottom = 40;
  static const double actionBarGap = 12;
  static const double actionBarFade = 24;

  /// Minimum touch target.
  static const double touchTarget = 48;

  // Motion
  static const Duration cardEntry = Duration(milliseconds: 240);
  static const Duration cardStagger = Duration(milliseconds: 40);
  static const double cardEntryOffset = 8;
  static const Duration barGrow = Duration(milliseconds: 500);
  static const Duration chevronTurn = Duration(milliseconds: 200);
  static const Duration closedResize = Duration(milliseconds: 250);
  static const Duration closedFade = Duration(milliseconds: 150);
  static const Duration heroFlight = Duration(milliseconds: 350);
  static const Duration detailEntry = Duration(milliseconds: 300);
  static const double detailEntryOffset = 16;
  static const Duration sheetUp = Duration(milliseconds: 300);
  static const Duration checkboxFill = Duration(milliseconds: 150);
  static const Duration amountCount = Duration(milliseconds: 250);
  static const Duration editedFade = Duration(milliseconds: 150);
  static const Duration summaryFade = Duration(milliseconds: 150);
  static const Duration buttonColor = Duration(milliseconds: 200);
  static const Duration sumBar = Duration(milliseconds: 200);
  static const Duration createFade = Duration(milliseconds: 250);
  static const Duration chipSwap = Duration(milliseconds: 250);
  static const Duration reducedFade = Duration(milliseconds: 150);

  static const Curve entryCurve = Curves.easeOutCubic;
}

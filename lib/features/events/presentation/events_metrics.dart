import 'package:material_ui/material_ui.dart';

import '../../outings/presentation/outings_metrics.dart';

/// Sizes, opacities and durations of the events module (designed at 360×800).
/// What the events share with the outings (the list header, the form, the
/// cards) comes from [OutingsMetrics]; colors from `AppTokens` and
/// `UserPalette`; radii 12, 16 and 24 are `radiusCard`, `radiusPanel` and
/// `radiusDialog`.
abstract final class EventsMetrics {
  // Shared with the outings module.
  static const double wideTypeScale = OutingsMetrics.wideTypeScale;
  static const double headerTopGap = OutingsMetrics.headerTopGap;
  static const double headerHeight = OutingsMetrics.headerHeight;
  static const double subLineHeight = OutingsMetrics.subLineHeight;
  static const double titleCollapsedHeight =
      OutingsMetrics.titleCollapsedHeight;
  static const double touchTarget = OutingsMetrics.touchTarget;
  static const double cardPadding = OutingsMetrics.cardPadding;
  static const double cardGap = OutingsMetrics.cardGap;
  static const double cardSpacing = OutingsMetrics.cardSpacing;
  static const double sectionGap = OutingsMetrics.sectionGap;
  static const double progressHeight = OutingsMetrics.progressHeight;
  static const double semanticTint = OutingsMetrics.semanticTint;
  static const double neutralTint = OutingsMetrics.neutralTint;
  static const double chipPaddingV = OutingsMetrics.chipPaddingV;
  static const double chipPaddingH = OutingsMetrics.chipPaddingH;
  static const double emptyTop = OutingsMetrics.emptyTop;
  static const double backSize = OutingsMetrics.backSize;
  static const double backLeft = OutingsMetrics.backLeft;
  static const double detailHeaderTop = OutingsMetrics.detailHeaderTop;
  static const double detailCover = OutingsMetrics.detailCover;
  static const double detailCoverIcon = OutingsMetrics.detailCoverIcon;
  static const double detailHeaderGap = OutingsMetrics.detailHeaderGap;
  static const double summaryPadding = OutingsMetrics.summaryPadding;
  static const double actionBarTop = OutingsMetrics.actionBarTop;
  static const double actionBarBottom = OutingsMetrics.actionBarBottom;
  static const double actionBarGap = OutingsMetrics.actionBarGap;
  static const double actionBarFade = OutingsMetrics.actionBarFade;
  static const double formBarHeight = OutingsMetrics.formBarHeight;
  static const double formTitleTop = OutingsMetrics.formTitleTop;
  static const double formFieldsGap = OutingsMetrics.formFieldsGap;
  static const double fieldGap = OutingsMetrics.fieldGap;
  static const double closeButton = OutingsMetrics.closeButton;
  static const double descriptionMinHeight =
      OutingsMetrics.descriptionMinHeight;
  static const double bottomBarTop = OutingsMetrics.bottomBarTop;
  static const double scrollTitleAfter = OutingsMetrics.scrollTitleAfter;
  static const double focusBorder = OutingsMetrics.focusBorder;
  static const double dashedBorder = OutingsMetrics.dashedBorder;
  static const double personAvatar = OutingsMetrics.personAvatar;

  static const double rowPaddingH = OutingsMetrics.personRowPaddingH;
  static const double rowPaddingV = OutingsMetrics.personRowPaddingV;
  static const double rowGap = OutingsMetrics.personRowGap;
  static const double dividerInset = OutingsMetrics.personDividerInset;
  static const Duration closedFade = OutingsMetrics.closedFade;

  // Limits (the security rules enforce the same ones).
  static const int participantsMin = 2;
  static const int participantsMax = 10;

  // Card
  static const double cover = OutingsMetrics.cover;
  static const double coverIcon = OutingsMetrics.coverIcon;
  static const double statusDot = 6;
  static const double settledRowHeight = 64;
  static const double settledCover = 40;
  static const double settledIcon = 20;
  static const double chevron = 24;
  static const double settledOpacity = 0.8;

  // Empty
  static const double emptyIcon = 48;
  static const double emptyIconSize = 24;
  static const double emptyIconGap = 8;

  // Form
  static const double chipHeight = 40;
  static const double chipAvatar = 30;
  static const double chipBorder = 1.5;
  static const double chipGap = 8;
  static const double chipPaddingStart = 4;
  static const double chipPaddingEnd = 14;
  static const double uncheckedOpacity = 0.6;
  static const double avatarStartScale = 0.9;
  static const double sectionRowHeight = 72;
  static const double sectionLead = 40;
  static const double sectionLeadIcon = 20;
  static const double sectionRowGap = 12;
  static const double amountMaxShare = 0.55;
  static const double sectionClip = 14;
  static const double addSectionHeight = 56;
  static const double emptySectionsPadding = 20;
  static const double emptySectionsIcon = 36;
  static const double emptySectionsIconIcon = 18;
  static const double emptySectionsIconGap = 8;
  static const double dashedRadius = 16;
  static const double dragElevation = 0;
  static const double dateFieldHeight = 56;

  // Detail
  static const double summaryColumnsGap = 12;
  static const double tabsHeight = 44;
  static const double tabsPadding = 4;
  static const double tabsGap = 16;
  static const double dotInactive = 0.38;
  static const double balanceBarHeight = 4;
  static const double balanceTick = 10;
  static const double balanceTickWidth = 1;
  static const double personRowMinHeight = 72;
  static const double transferRowMinHeight = 64;
  static const double transferAvatar = 32;
  static const double transferArrow = 16;
  static const double mineRowTint = 0.03;
  static const double paidAmountOpacity = 0.6;
  static const double sheetPartsRadius = 12;
  static const double sheetPhoto = 56;
  static const double sheetPhotoIcon = 24;
  static const double sheetAvatar = 32;
  static const double sheetRowHeight = 48;
  static const double noShowOpacity = 0.5;
  static const double unitsChip = 22;

  // Motion
  static const Duration cardEntry = OutingsMetrics.cardEntry;
  static const Duration cardStagger = OutingsMetrics.cardStagger;
  static const double cardEntryOffset = OutingsMetrics.cardEntryOffset;
  static const Duration barGrow = OutingsMetrics.barGrow;
  static const Duration chevronTurn = OutingsMetrics.chevronTurn;
  static const Duration closedResize = OutingsMetrics.closedResize;
  static const Duration heroFlight = OutingsMetrics.heroFlight;
  static const Duration detailEntry = OutingsMetrics.detailEntry;
  static const double detailEntryOffset = OutingsMetrics.detailEntryOffset;
  static const Duration createFade = OutingsMetrics.createFade;
  static const Duration chipSwap = OutingsMetrics.chipSwap;
  static const Duration reducedFade = OutingsMetrics.reducedFade;
  static const Duration chipSelect = Duration(milliseconds: 150);
  static const Duration dotPulse = Duration(milliseconds: 1600);
  static const double dotPulseLow = 0.4;
  static const int dotPulses = 12;
  static const Duration tabSlide = Duration(milliseconds: 250);
  static const Duration tabFade = Duration(milliseconds: 200);
  static const Duration totalCount = Duration(milliseconds: 400);
  static const Duration balanceGrow = Duration(milliseconds: 400);
  static const Duration balanceStagger = Duration(milliseconds: 40);
  static const Duration paidFade = Duration(milliseconds: 300);

  static const Curve entryCurve = OutingsMetrics.entryCurve;
  static const Curve slideCurve = Curves.fastOutSlowIn;
}

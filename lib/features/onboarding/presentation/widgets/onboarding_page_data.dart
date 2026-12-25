import "package:wspace/core/helpers/constants/app_assets.dart";

class OnboardingPageData {
  const OnboardingPageData({
    required this.image,
    required this.title,
    required this.description,
  });

  final String image;
  final String title;
  final String description;
}

const List<OnboardingPageData> onboardingPages = [
  OnboardingPageData(
    image: AppAssets.onboardingOne,
    title: "اعمل في المكان المناسب لك",
    description: "اكتشف افضل اماكن العمل سواء كنت بتدور على مكتب فردي او مساحات مشتركة او قاعة اجتماعات",
  ),
  OnboardingPageData(
    image: AppAssets.onboardingTwo,
    title: "اكتشف أفضل الأماكن",
    description: "تصفح أماكن العمل المتاحة ، اقرأ التقييمات ، و شوف الصور والتفاصيل قبل ما تحجز.",
  ),
  OnboardingPageData(
    image: AppAssets.onboardingThree,
    title: "اجمع النقاط",
    description: "كل مرة تحجز فيها مكان وتكمل شغلك هتكسب نقاط تقدر تستخدمها كخصومات في حجوزاتك الجاية",
  ),
];

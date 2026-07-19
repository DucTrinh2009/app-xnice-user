class HomeCustomerReview {
  const HomeCustomerReview({
    required this.id,
    required this.rating,
    required this.titleByLocale,
    required this.bodyByLocale,
    required this.reviewerName,
    required this.reviewerLocationByLocale,
    required this.avatarUrl,
  });

  final String id;
  final int rating;
  final Map<String, String> titleByLocale;
  final Map<String, String> bodyByLocale;
  final String reviewerName;
  final Map<String, String> reviewerLocationByLocale;
  final String avatarUrl;

  String title(String locale) => titleByLocale[locale] ?? titleByLocale['vi'] ?? '';
  String body(String locale) => bodyByLocale[locale] ?? bodyByLocale['vi'] ?? '';
  String reviewerLocation(String locale) =>
      reviewerLocationByLocale[locale] ?? reviewerLocationByLocale['vi'] ?? '';
}

const homeCustomerReviews = [
  HomeCustomerReview(
    id: 'review-lucy',
    rating: 5,
    titleByLocale: {
      'vi': 'Hệ thống đặt lịch hẹn tốt nhất',
      'en': 'The best appointment booking system',
    },
    bodyByLocale: {
      'vi': 'Tôi đã thử nhiều ứng dụng đặt lịch làm đẹp, nhưng XNice giúp tôi tìm salon phù hợp và xác nhận lịch chỉ trong vài phút.',
      'en': "I've tried many beauty booking apps, but XNice helps me find the right salon and confirm an appointment in just a few minutes.",
    },
    reviewerName: 'Lucy',
    reviewerLocationByLocale: {'vi': 'London, UK', 'en': 'London, UK'},
    avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=150&auto=format&fit=crop',
  ),
  HomeCustomerReview(
    id: 'review-dan',
    rating: 5,
    titleByLocale: {
      'vi': 'Dễ dàng sử dụng và khám phá',
      'en': 'Easy to use and explore',
    },
    bodyByLocale: {
      'vi': 'Giao diện rõ ràng, dễ lọc theo khu vực và dịch vụ. Tôi thường xuyên khám phá salon mới gần chỗ làm mà không mất nhiều thời gian.',
      'en': 'The interface is clear and makes it easy to filter by area and service. I often discover new salons near work without spending much time.',
    },
    reviewerName: 'Dan',
    reviewerLocationByLocale: {'vi': 'New York, USA', 'en': 'New York, USA'},
    avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=150&auto=format&fit=crop',
  ),
  HomeCustomerReview(
    id: 'review-dale',
    rating: 5,
    titleByLocale: {
      'vi': 'Rất hữu ích cho việc tìm thợ cắt tóc nam',
      'en': 'Very helpful for finding barbers',
    },
    bodyByLocale: {
      'vi': 'Tôi có thể xem dịch vụ, giá và lịch trống trước khi đặt. Rất tiện khi cần cắt tóc gấp cuối tuần.',
      'en': 'I can see services, prices, and available slots before booking. Very handy when I need a quick haircut on the weekend.',
    },
    reviewerName: 'Dale',
    reviewerLocationByLocale: {'vi': 'Sydney, Úc', 'en': 'Sydney, Australia'},
    avatarUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?q=80&w=150&auto=format&fit=crop',
  ),
  HomeCustomerReview(
    id: 'review-cameron',
    rating: 5,
    titleByLocale: {
      'vi': 'Ứng dụng tôi thường dùng khi cần chăm sóc bản thân',
      'en': 'My go-to app for self-care',
    },
    bodyByLocale: {
      'vi': 'Từ nail đến spa, mọi thứ đều gọn trong một nơi. Nhắc lịch và xem lại salon yêu thích giúp tôi không bỏ lỡ hẹn.',
      'en': 'From nails to spa, everything is in one place. Reminders and revisiting favorite salons help me never miss an appointment.',
    },
    reviewerName: 'Cameron',
    reviewerLocationByLocale: {'vi': 'Edinburgh, UK', 'en': 'Edinburgh, UK'},
    avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?q=80&w=150&auto=format&fit=crop',
  ),
];

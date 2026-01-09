class Review {
  final int productId;
  final String reviewText;
  final int rating;

  Review({
    required this.productId,
    required this.reviewText,
    required this.rating,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      productId: json['product_id'],
      reviewText: json['review_text'],
      rating: json['rating'],
    );
  }
}

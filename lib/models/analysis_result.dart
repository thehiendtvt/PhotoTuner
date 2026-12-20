/// Kết quả phân tích ảnh (tất cả đã tính trên ảnh thu nhỏ tối đa 800px).
/// Lớp này chỉ chứa số thuần nên có thể gửi qua isolate (compute).
class AnalysisResult {
  /// Độ sáng trung bình, 0..1.
  final double brightness;

  /// Tương phản = độ lệch chuẩn của độ sáng, khoảng 0..0.5.
  final double contrast;

  /// % pixel gần trắng (>= 245/255), 0..100.
  final double highlightClip;

  /// % pixel gần đen (<= 10/255), 0..100.
  final double shadowClip;

  /// Giá trị trung bình từng kênh màu, 0..255.
  final double avgR, avgG, avgB;

  /// Tỷ lệ R/B: >1 ảnh ngả ấm (vàng/cam), <1 ảnh ngả lạnh (xanh).
  final double colorTempRatio;

  /// (G - (R+B)/2) / 255: dương = ám xanh lá, âm = ám hồng/tím.
  final double tintShift;

  /// Độ sắc nét = trung bình gradient độ sáng, 0..1 (thường 0.01–0.08).
  final double sharpness;

  /// Độ bão hòa trung bình (HSV), 0..1.
  final double saturation;

  /// Ước lượng nhiễu: dao động nhỏ trong vùng phẳng, 0..1.
  final double noiseLevel;

  /// Phân vị 5% và 95% của độ sáng (đại diện "đen nhất" và "trắng nhất").
  final double p5, p95;

  /// Độ sáng vùng giữa trừ độ sáng vùng rìa (>0: giữa sáng hơn rìa).
  final double centerEdgeDelta;

  final int width, height;

  const AnalysisResult({
    required this.brightness,
    required this.contrast,
    required this.highlightClip,
    required this.shadowClip,
    required this.avgR,
    required this.avgG,
    required this.avgB,
    required this.colorTempRatio,
    required this.tintShift,
    required this.sharpness,
    required this.saturation,
    required this.noiseLevel,
    required this.p5,
    required this.p95,
    required this.centerEdgeDelta,
    required this.width,
    required this.height,
  });
}

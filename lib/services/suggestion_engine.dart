import '../models/analysis_result.dart';
import '../models/param_names.dart';
import '../models/suggestion.dart';

/// Làm tròn + giới hạn về số nguyên trong [lo, hi].
int _ci(num v, int lo, int hi) => v.round().clamp(lo, hi).toInt();

String _pct(double v) => '${(v * 100).round()}%';

/// Sinh danh sách gợi ý từ kết quả phân tích.
///
/// Các giá trị là điểm khởi đầu trên thang -100…+100 của Gallery Xiaomi;
/// người dùng nên vừa chỉnh vừa nhìn ảnh để quyết định mức cuối cùng.
/// Kết quả được sắp xếp: ưu tiên cao → trung bình → tùy chọn.
List<Suggestion> buildSuggestions(AnalysisResult a) {
  final list = <Suggestion>[];

  // ---------- PHƠI SÁNG / ĐỘ SÁNG ----------
  // Mục tiêu độ sáng trung bình khoảng 46%.
  final double diff = 0.46 - a.brightness;
  if (diff.abs() > 0.07) {
    var v = _ci(diff * 110, -50, 50);
    var reason = diff > 0
        ? 'Ảnh khá tối (độ sáng TB ${_pct(a.brightness)}), cần tăng sáng tổng thể.'
        : 'Ảnh khá sáng (độ sáng TB ${_pct(a.brightness)}), nên giảm để khỏi cháy.';
    if (diff > 0 && a.highlightClip > 3) {
      // Ảnh tối nhưng có vùng sáng gắt (đèn, trời): đừng tăng mạnh kẻo cháy.
      v = (v / 3).round();
      reason =
          'Ảnh tối nhưng có vùng sáng gắt (${a.highlightClip.toStringAsFixed(1)}% gần trắng) '
          '→ chỉ tăng nhẹ, ưu tiên tăng Đổ bóng.';
    }
    list.add(Suggestion.numeric(
      name: P.exposure,
      value: v,
      reason: reason,
      priority: diff.abs() > 0.16 ? Priority.high : Priority.medium,
    ));
  } else if (diff.abs() > 0.035) {
    list.add(Suggestion.numeric(
      name: P.brightness,
      value: _ci(diff * 150, -20, 20),
      reason: diff > 0
          ? 'Ảnh hơi tối, nâng nhẹ vùng tông trung.'
          : 'Ảnh hơi sáng, hạ nhẹ vùng tông trung.',
      priority: Priority.low,
    ));
  }

  // ---------- TƯƠNG PHẢN ----------
  if (a.contrast < 0.14) {
    list.add(Suggestion.numeric(
      name: P.contrast,
      value: _ci((0.18 - a.contrast) * 400, 8, 45),
      reason: 'Ảnh khá phẳng/xám (độ lệch chuẩn ${(a.contrast * 100).round()}), '
          'tăng để có chiều sâu.',
      priority: a.contrast < 0.10 ? Priority.high : Priority.medium,
    ));
  } else if (a.contrast > 0.30) {
    list.add(Suggestion.numeric(
      name: P.contrast,
      value: -_ci((a.contrast - 0.26) * 300, 8, 40),
      reason: 'Ảnh khá gắt (độ lệch chuẩn ${(a.contrast * 100).round()}), '
          'giảm để mềm và giữ chi tiết.',
      priority: a.contrast > 0.34 ? Priority.high : Priority.medium,
    ));
  }

  // ---------- NỔI BẬT (vùng sáng) ----------
  if (a.highlightClip > 1.5) {
    list.add(Suggestion.numeric(
      name: P.highlights,
      value: -_ci(15 + a.highlightClip * 3, 15, 70),
      reason: '${a.highlightClip.toStringAsFixed(1)}% pixel gần trắng, '
          'hạ để lấy lại chi tiết mây/vùng sáng.',
      priority: a.highlightClip > 6 ? Priority.high : Priority.medium,
    ));
  }

  // ---------- ĐỔ BÓNG (vùng tối) ----------
  if (a.shadowClip > 3 || (a.p5 < 0.03 && a.brightness < 0.4)) {
    list.add(Suggestion.numeric(
      name: P.shadows,
      value: _ci(15 + a.shadowClip * 3, 15, 60),
      reason: '${a.shadowClip.toStringAsFixed(1)}% pixel gần đen, '
          'nâng để thấy chi tiết trong bóng tối.',
      priority: a.shadowClip > 10 ? Priority.high : Priority.medium,
    ));
  }

  // ---------- PHẠM VI SÁNG (điểm trắng) ----------
  if (a.p95 < 0.80 && a.highlightClip < 1) {
    list.add(Suggestion.numeric(
      name: P.whites,
      value: _ci((0.90 - a.p95) * 200, 8, 50),
      reason: 'Vùng sáng nhất mới ~${_pct(a.p95)}, chưa có điểm trắng thật nên ảnh hơi đục.',
      priority: Priority.medium,
    ));
  } else if (a.highlightClip > 4) {
    list.add(Suggestion.numeric(
      name: P.whites,
      value: -_ci(10 + a.highlightClip * 2, 10, 40),
      reason: 'Điểm trắng bị đẩy quá cao, hạ để tránh cháy trắng.',
      priority: Priority.low,
    ));
  }

  // ---------- PHẠM VI TỐI (điểm đen) ----------
  if (a.p5 > 0.10 && a.shadowClip < 2) {
    list.add(Suggestion.numeric(
      name: P.blacks,
      value: -_ci((a.p5 - 0.04) * 250, 8, 50),
      reason: 'Vùng tối nhất mới ~${_pct(a.p5)}, ảnh hơi bạc/mờ sương; hạ để có đen thật.',
      priority: Priority.medium,
    ));
  } else if (a.shadowClip > 6) {
    list.add(Suggestion.numeric(
      name: P.blacks,
      value: _ci(8 + a.shadowClip * 1.5, 8, 35),
      reason: 'Điểm đen quá sâu, nâng nhẹ để khỏi bệt đen.',
      priority: Priority.low,
    ));
  }

  // ---------- ĐƯỜNG CONG ----------
  if (a.contrast < 0.14) {
    list.add(const Suggestion(
      name: P.curve,
      valueText: 'S-curve nhẹ',
      reason: 'Hạ điểm 1/4 khoảng 5% và nâng điểm 3/4 khoảng 5% '
          'để tăng chiều sâu mà không cháy.',
      priority: Priority.low,
    ));
  } else if (a.contrast > 0.30) {
    list.add(const Suggestion(
      name: P.curve,
      valueText: 'Kéo phẳng nhẹ',
      reason: 'Nâng đầu trái và hạ đầu phải một chút để ảnh mềm lại.',
      priority: Priority.low,
    ));
  }

  // ---------- BÃO HÒA / ĐỘ RỰC MÀU ----------
  // saturation < 0.05: gần như ảnh đen trắng -> bỏ qua.
  if (a.saturation >= 0.05) {
    if (a.saturation < 0.18) {
      list.add(Suggestion.numeric(
        name: P.saturation,
        value: _ci((0.30 - a.saturation) * 150, 8, 40),
        reason: 'Màu khá nhạt (bão hòa TB ${_pct(a.saturation)}), tăng cho tươi hơn.',
        priority: Priority.medium,
      ));
      list.add(Suggestion.numeric(
        name: P.vibrance,
        value: _ci((0.30 - a.saturation) * 200, 10, 40),
        reason: 'Dùng cùng Bão hòa để tăng màu nhạt mà không làm da bị chói.',
        priority: Priority.medium,
      ));
    } else if (a.saturation < 0.28) {
      list.add(Suggestion.numeric(
        name: P.vibrance,
        value: _ci((0.30 - a.saturation) * 200, 8, 25),
        reason: 'Màu hơi nhạt, tăng nhẹ các màu yếu mà giữ màu da tự nhiên.',
        priority: Priority.low,
      ));
    } else if (a.saturation > 0.55) {
      list.add(Suggestion.numeric(
        name: P.saturation,
        value: -_ci((a.saturation - 0.50) * 100, 8, 40),
        reason: 'Màu rất đậm (bão hòa TB ${_pct(a.saturation)}), giảm để khỏi chói mắt.',
        priority: Priority.medium,
      ));
    }
  }

  // ---------- NHIỆT ĐỘ MÀU ----------
  final double ratio = a.colorTempRatio;
  if (ratio > 1.5) {
    list.add(Suggestion.numeric(
      name: P.temperature,
      value: -_ci((ratio - 1.25) * 50, 8, 40),
      reason: 'Ảnh ngả vàng/cam (R/B = ${ratio.toStringAsFixed(2)}). '
          'Giảm nếu không cố ý làm tông ấm (hoàng hôn, đèn vàng).',
      priority: ratio > 1.8 ? Priority.high : Priority.medium,
    ));
  } else if (ratio < 0.85) {
    list.add(Suggestion.numeric(
      name: P.temperature,
      value: _ci((1.0 - ratio) * 100, 8, 40),
      reason: 'Ảnh ngả xanh/lạnh (R/B = ${ratio.toStringAsFixed(2)}). '
          'Tăng ấm lại nếu không cố ý làm tông lạnh.',
      priority: ratio < 0.7 ? Priority.high : Priority.medium,
    ));
  }

  // ---------- SẮC THÁI ----------
  // Quy ước ở đây: dương = về phía hồng/tím, âm = về phía xanh lá.
  if (a.tintShift.abs() > 0.03) {
    final bool green = a.tintShift > 0;
    list.add(Suggestion.numeric(
      name: P.tint,
      value: _ci(a.tintShift * 400, -30, 30),
      reason: green
          ? 'Ảnh hơi ám xanh lá, đẩy về phía hồng/tím.'
          : 'Ảnh hơi ám hồng/tím, đẩy về phía xanh lá.',
      priority: a.tintShift.abs() > 0.06 ? Priority.medium : Priority.low,
    ));
  }

  // ---------- HSL (gợi ý kèm theo khi ám xanh lá rõ) ----------
  if (a.tintShift > 0.04 && a.saturation > 0.2) {
    list.add(const Suggestion(
      name: P.hsl,
      valueText: 'Xanh lá: Bão hòa -10 ~ -20',
      reason: 'Ảnh ám xanh lá; giảm riêng màu xanh lá để da và tông màu trung tính hơn.',
      priority: Priority.low,
    ));
  }

  // ---------- ĐỘ SẮC NÉT / GIẢM NHIỄU ----------
  final bool noisy = a.noiseLevel > 0.012;
  if (a.sharpness < 0.015) {
    list.add(Suggestion.numeric(
      name: P.sharpness,
      value: noisy ? 25 : 35,
      reason: 'Ảnh khá mềm/nhòe (độ nét ${(a.sharpness * 1000).round()}). '
          '${noisy ? 'Tăng vừa phải vì ảnh đã có nhiễu.' : 'Tăng để rõ chi tiết.'}',
      priority: Priority.high,
    ));
  } else if (a.sharpness < 0.03) {
    list.add(Suggestion.numeric(
      name: P.sharpness,
      value: noisy ? 10 : 20,
      reason: 'Ảnh hơi mềm, tăng nhẹ độ nét.',
      priority: Priority.medium,
    ));
  }

  if (noisy || (a.brightness < 0.28 && a.noiseLevel > 0.008)) {
    list.add(Suggestion.numeric(
      name: P.denoise,
      value: _ci(20 + (a.noiseLevel - 0.012) * 2500, 20, 70),
      reason: 'Phát hiện nhiễu hạt (nhất là vùng tối/phẳng). '
          'Đừng đẩy quá cao kẻo da bị bệt như tranh sáp.',
      priority: a.noiseLevel > 0.02 ? Priority.high : Priority.medium,
    ));
  }

  // ---------- MỜ VIỀN ----------
  if (a.centerEdgeDelta < 0.03 &&
      a.brightness > 0.2 &&
      a.brightness < 0.8 &&
      a.saturation >= 0.05) {
    list.add(const Suggestion(
      name: P.vignette,
      valueText: '10 ~ 20 (tối viền nhẹ)',
      reason: 'Ảnh sáng đều từ giữa ra rìa; làm tối viền nhẹ giúp mắt dồn vào chủ thể.',
      priority: Priority.low,
    ));
  }

  // Sắp xếp theo ưu tiên (giữ nguyên thứ tự gốc trong cùng nhóm).
  return [
    ...list.where((s) => s.priority == Priority.high),
    ...list.where((s) => s.priority == Priority.medium),
    ...list.where((s) => s.priority == Priority.low),
  ];
}

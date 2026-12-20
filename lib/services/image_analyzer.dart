import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../models/analysis_result.dart';

/// Cạnh dài tối đa khi phân tích (giúp phân tích nhanh).
const int kMaxAnalysisSide = 800;

/// Phân tích ảnh từ đường dẫn file. Chạy trong isolate để UI không bị đơ.
Future<AnalysisResult> analyzeImageFile(String path) async {
  final bytes = await File(path).readAsBytes();
  return compute(_analyzeBytes, bytes);
}

/// Hàm phân tích thật sự (top-level để dùng được với `compute`).
AnalysisResult _analyzeBytes(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    throw const FormatException('Không đọc được ảnh này.');
  }

  // 1) Xoay đúng chiều theo EXIF, rồi thu nhỏ còn tối đa 800px.
  var image = img.bakeOrientation(decoded);
  if (math.max(image.width, image.height) > kMaxAnalysisSide) {
    image = image.width >= image.height
        ? img.copyResize(image,
            width: kMaxAnalysisSide, interpolation: img.Interpolation.linear)
        : img.copyResize(image,
            height: kMaxAnalysisSide, interpolation: img.Interpolation.linear);
  }

  final int w = image.width;
  final int h = image.height;
  final int n = w * h;

  final lum = Float32List(n); // độ sáng từng pixel, 0..1
  final hist = List<int>.filled(256, 0); // histogram độ sáng

  double sumL = 0, sumL2 = 0, sumR = 0, sumG = 0, sumB = 0, sumSat = 0;
  double sumCenter = 0, sumEdge = 0;
  int hi = 0, lo = 0, centerN = 0, edgeN = 0;

  // Vùng giữa (25%–75%) và vùng rìa (12.5% ngoài cùng) để đo "mờ viền".
  final int cx0 = w ~/ 4, cx1 = (w * 3) ~/ 4, cy0 = h ~/ 4, cy1 = (h * 3) ~/ 4;
  final int ex0 = w ~/ 8, ex1 = (w * 7) ~/ 8, ey0 = h ~/ 8, ey1 = (h * 7) ~/ 8;

  // 2) Lượt quét 1: độ sáng, màu, bão hòa, histogram, clip.
  int i = 0;
  for (int y = 0; y < h; y++) {
    for (int x = 0; x < w; x++, i++) {
      final p = image.getPixel(x, y);
      // rNormalized luôn 0..1 dù ảnh 8/16 bit -> nhân 255 cho thống nhất.
      final double r = p.rNormalized * 255.0;
      final double g = p.gNormalized * 255.0;
      final double b = p.bNormalized * 255.0;

      final double maxC = math.max(r, math.max(g, b));
      final double minC = math.min(r, math.min(g, b));
      sumSat += maxC == 0 ? 0.0 : (maxC - minC) / maxC;

      final double l = (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255.0;
      lum[i] = l;
      sumL += l;
      sumL2 += l * l;
      sumR += r;
      sumG += g;
      sumB += b;

      final int l255 = (l * 255).round().clamp(0, 255).toInt();
      hist[l255]++;
      if (l255 >= 245) hi++;
      if (l255 <= 10) lo++;

      if (x >= cx0 && x < cx1 && y >= cy0 && y < cy1) {
        sumCenter += l;
        centerN++;
      } else if (x < ex0 || x >= ex1 || y < ey0 || y >= ey1) {
        sumEdge += l;
        edgeN++;
      }
    }
  }

  final double mean = sumL / n;
  final double variance = math.max(0.0, sumL2 / n - mean * mean);
  final double contrast = math.sqrt(variance);

  // Phân vị từ histogram.
  double percentile(double q) {
    final double target = n * q;
    int acc = 0;
    for (int k = 0; k < 256; k++) {
      acc += hist[k];
      if (acc >= target) return k / 255.0;
    }
    return 1.0;
  }

  // 3) Lượt quét 2: độ sắc nét (gradient) và ước lượng nhiễu (vùng phẳng).
  double gradSum = 0, noiseSum = 0;
  int gradCount = 0, noiseCount = 0;
  for (int y = 1; y < h - 1; y++) {
    for (int x = 1; x < w - 1; x++) {
      final int idx = y * w + x;
      final double c = lum[idx];
      final double right = lum[idx + 1];
      final double down = lum[idx + w];
      final double g = (right - c).abs() + (down - c).abs();
      gradSum += g;
      gradCount++;

      // Vùng phẳng (gradient nhỏ): dao động quanh trung bình 4 lân cận ~ nhiễu.
      if (g < 0.06) {
        final double local =
            (lum[idx - 1] + right + lum[idx - w] + down) / 4.0;
        noiseSum += (c - local).abs();
        noiseCount++;
      }
    }
  }

  final double avgR = sumR / n, avgG = sumG / n, avgB = sumB / n;

  return AnalysisResult(
    brightness: mean,
    contrast: contrast,
    highlightClip: hi * 100.0 / n,
    shadowClip: lo * 100.0 / n,
    avgR: avgR,
    avgG: avgG,
    avgB: avgB,
    colorTempRatio: avgR / math.max(avgB, 1.0),
    tintShift: (avgG - (avgR + avgB) / 2) / 255.0,
    sharpness: gradCount == 0 ? 0.0 : gradSum / gradCount,
    saturation: sumSat / n,
    noiseLevel: noiseCount == 0 ? 0.0 : noiseSum / noiseCount,
    p5: percentile(0.05),
    p95: percentile(0.95),
    centerEdgeDelta: (centerN == 0 || edgeN == 0)
        ? 0.0
        : (sumCenter / centerN) - (sumEdge / edgeN),
    width: w,
    height: h,
  );
}

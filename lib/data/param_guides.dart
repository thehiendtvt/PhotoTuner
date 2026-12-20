import '../models/param_names.dart';

/// Nội dung giải thích một thông số.
class ParamGuide {
  final String name;
  final String group;
  final String description;
  final String whenUp;
  final String whenDown;
  final String tip;

  const ParamGuide({
    required this.name,
    required this.group,
    required this.description,
    required this.whenUp,
    required this.whenDown,
    required this.tip,
  });
}

/// Toàn bộ 21 thông số theo thứ tự hiển thị.
const List<ParamGuide> kParamGuides = [
  ParamGuide(
    name: P.exposure,
    group: 'Ánh sáng',
    description:
        'Thay đổi tổng lượng ánh sáng của cả bức ảnh, giống như chụp lại với thời gian phơi sáng dài hơn hoặc ngắn hơn. Tác động lên mọi vùng sáng – tối cùng lúc.',
    whenUp: 'Ảnh thiếu sáng, chụp ngược sáng, chụp trong nhà hoặc ban đêm.',
    whenDown: 'Ảnh quá sáng, bầu trời hoặc da mặt bị cháy trắng.',
    tip:
        'Chỉnh Phơi sáng đầu tiên, sau đó mới tinh chỉnh bằng Nổi bật và Đổ bóng. Mỗi lần nên chỉnh vừa phải (khoảng ±10 đến ±30).',
  ),
  ParamGuide(
    name: P.brightness,
    group: 'Ánh sáng',
    description:
        'Làm sáng hoặc tối chủ yếu vùng tông trung. Nhẹ tay hơn Phơi sáng nên ít làm cháy vùng sáng hay bệt vùng tối.',
    whenUp: 'Ảnh chỉ hơi tối, muốn nâng nhẹ mà không đổi độ tương phản nhiều.',
    whenDown: 'Ảnh hơi sáng, hơi bệch.',
    tip:
        'Nếu đã chỉnh Phơi sáng thì thường không cần dùng thêm Độ sáng; chọn một trong hai để ảnh khỏi bị xám.',
  ),
  ParamGuide(
    name: P.contrast,
    group: 'Ánh sáng',
    description:
        'Khoảng cách giữa vùng sáng và vùng tối. Tăng tương phản làm ảnh có chiều sâu, giảm làm ảnh mềm và phẳng hơn.',
    whenUp: 'Ảnh xám xịt, thiếu chiều sâu (trời mù, ảnh chụp qua kính).',
    whenDown: 'Ảnh gắt, mất chi tiết cả vùng sáng lẫn tối; chân dung cần da mềm.',
    tip:
        'Tăng tương phản làm màu đậm lên một chút, nên cân nhắc giảm Bão hòa nhẹ khi tăng nhiều.',
  ),
  ParamGuide(
    name: P.highlights,
    group: 'Ánh sáng',
    description:
        'Chỉ tác động vùng sáng (mây, đèn, da sáng) mà gần như không đụng vùng tối.',
    whenUp: 'Vùng sáng bị xỉn, muốn rực lên (ít khi cần).',
    whenDown:
        'Bầu trời bị cháy, đèn quá chói, muốn lấy lại chi tiết của mây và vùng sáng.',
    tip:
        'Giảm Nổi bật (giá trị âm) là cách cứu ảnh cháy sáng hiệu quả nhất; kết hợp tăng nhẹ Đổ bóng để ảnh cân bằng.',
  ),
  ParamGuide(
    name: P.shadows,
    group: 'Ánh sáng',
    description:
        'Chỉ tác động vùng tối (bóng râm, góc tối, tóc đen) mà gần như không đụng vùng sáng.',
    whenUp:
        'Mặt người bị ngược sáng, bóng râm quá đen, muốn thấy chi tiết trong tối.',
    whenDown: 'Muốn bóng đậm hơn, ảnh kịch tính hơn.',
    tip:
        'Tăng quá nhiều sẽ làm ảnh phẳng và lộ nhiễu; nên dừng ở khoảng +20 đến +50 và kiểm tra vùng tối còn sạch không.',
  ),
  ParamGuide(
    name: P.whites,
    group: 'Ánh sáng',
    description:
        'Đặt điểm trắng của ảnh – quyết định vùng sáng nhất sẽ trắng đến mức nào.',
    whenUp: 'Ảnh chưa có điểm trắng thật, nhìn hơi xám hoặc đục.',
    whenDown: 'Vùng trắng bị cháy, mất chi tiết.',
    tip:
        'Dùng Phạm vi sáng để định "trần" sáng của ảnh, còn Nổi bật để chỉnh chi tiết bên trong vùng sáng.',
  ),
  ParamGuide(
    name: P.blacks,
    group: 'Ánh sáng',
    description:
        'Đặt điểm đen của ảnh – quyết định vùng tối nhất sẽ đen đến mức nào.',
    whenUp: 'Vùng tối bị bệt đen, muốn nâng đen lên (phong cách mềm, kiểu phim).',
    whenDown: 'Ảnh bị mờ sương, đen chưa đủ đen.',
    tip:
        'Hạ nhẹ Phạm vi tối giúp ảnh "sạch" và có chiều sâu; kéo quá tay sẽ bệt đen mất chi tiết.',
  ),
  ParamGuide(
    name: P.saturation,
    group: 'Màu sắc',
    description:
        'Tăng hoặc giảm cường độ của mọi màu như nhau (cả màu nhạt lẫn màu vốn đã đậm).',
    whenUp: 'Ảnh nhạt màu, xỉn.',
    whenDown: 'Màu quá chói, da người bị cam/đỏ, muốn tông nhẹ nhàng.',
    tip:
        'Bão hòa tác động toàn bộ màu nên rất dễ quá tay. Ưu tiên dùng Độ rực màu trước, hoặc giữ Bão hòa trong khoảng ±20.',
  ),
  ParamGuide(
    name: P.vibrance,
    group: 'Màu sắc',
    description:
        'Tăng màu "thông minh": chủ yếu làm tươi các màu đang nhạt và bảo vệ màu đã đậm, nên da người ít bị ám cam.',
    whenUp: 'Ảnh phong cảnh, đồ ăn, ảnh nhạt màu nhưng không muốn bị chói.',
    whenDown: 'Muốn giảm nhẹ các màu nhạt để có phong cách trầm.',
    tip: 'Ảnh chân dung: dùng Độ rực màu thay cho Bão hòa.',
  ),
  ParamGuide(
    name: P.curve,
    group: 'Ánh sáng',
    description:
        'Điều khiển chi tiết tông sáng – tối bằng một đường cong. Kéo điểm lên là sáng hơn, kéo xuống là tối hơn đúng tại vùng đó.',
    whenUp:
        'Tạo đường cong chữ S (nâng vùng sáng, hạ vùng tối) để tăng tương phản có kiểm soát.',
    whenDown:
        'Kéo phẳng đường cong (đảo chữ S) để ảnh mềm, kiểu matte.',
    tip:
        'Thử chữ S nhẹ: hạ điểm 1/4 khoảng 5%, nâng điểm 3/4 khoảng 5%. Nếu Gallery có đường cong từng kênh R/G/B, dùng để sửa ám màu.',
  ),
  ParamGuide(
    name: P.hsl,
    group: 'Màu sắc',
    description:
        'Chỉnh riêng từng nhóm màu (đỏ, cam, vàng, xanh lá, xanh dương...) theo 3 yếu tố: Sắc độ (Hue), Bão hòa (Saturation) và Độ sáng (Luminance).',
    whenUp:
        'Tăng bão hòa hoặc độ sáng của đúng một màu: trời xanh hơn, cỏ tươi hơn, da sáng hơn (màu cam).',
    whenDown:
        'Giảm màu gây phiền: giảm xanh lá khi ảnh ám xanh, giảm cam/đỏ khi da quá đậm.',
    tip:
        'Trời → chỉnh xanh dương/aqua. Da người → chỉnh cam/đỏ (đừng kéo Sắc độ nhiều). Cây cỏ → chỉnh vàng/xanh lá.',
  ),
  ParamGuide(
    name: P.posterize,
    group: 'Hiệu ứng',
    description:
        'Giảm số mức màu/tông, tạo hiệu ứng "bệt" như tranh in poster hoặc tranh vẽ.',
    whenUp: 'Chỉ khi muốn hiệu ứng nghệ thuật: tranh vẽ, pop-art.',
    whenDown: 'Giữ ở 0 cho ảnh bình thường.',
    tip:
        'Không dùng cho ảnh đời thường vì làm mất chuyển sắc mượt trên da và bầu trời.',
  ),
  ParamGuide(
    name: P.temperature,
    group: 'Màu sắc',
    description:
        'Dịch ảnh về phía ấm (vàng/cam) hoặc lạnh (xanh dương); về bản chất là chỉnh cân bằng trắng.',
    whenUp:
        'Ảnh bị ám xanh/lạnh (bóng râm, trời nhiều mây, đèn huỳnh quang) → làm ấm lại.',
    whenDown:
        'Ảnh bị ám vàng/cam (đèn dây tóc, đèn vàng trong nhà) → làm mát lại.',
    tip:
        'Lấy một vật trắng/xám trong ảnh làm chuẩn: nó phải trông trung tính. Cố ý để tông ấm (hoàng hôn) hay lạnh (phong cách điện ảnh) cũng là lựa chọn đẹp.',
  ),
  ParamGuide(
    name: P.tint,
    group: 'Màu sắc',
    description:
        'Dịch ảnh giữa xanh lá và hồng/tím, là trục vuông góc với Nhiệt độ màu.',
    whenUp: 'Ảnh ám xanh lá (đèn huỳnh quang, nhiều cây cối) → đẩy về phía hồng/tím.',
    whenDown: 'Ảnh ám hồng/tím → đẩy về phía xanh lá.',
    tip:
        'Sắc thái thường chỉ cần chỉnh rất nhỏ (±5 đến ±15). Chỉnh Nhiệt độ màu trước rồi mới dùng Sắc thái. Chiều dấu có thể khác tùy phiên bản Gallery, hãy nhìn ảnh để kiểm tra.',
  ),
  ParamGuide(
    name: P.fade,
    group: 'Hiệu ứng',
    description:
        'Nâng điểm đen lên, làm vùng tối bị "xám nhạt" – tạo phong cách phim cũ, matte, vintage.',
    whenUp: 'Muốn ảnh kiểu retro/film, mềm mại.',
    whenDown: 'Giữ 0 nếu muốn đen sâu và ảnh rõ nét.',
    tip: 'Kết hợp Bạc màu nhẹ với Nhiệt độ màu hơi ấm cho cảm giác phim cũ.',
  ),
  ParamGuide(
    name: P.sharpness,
    group: 'Chi tiết',
    description: 'Tăng độ rõ của các đường biên, làm chi tiết trông sắc hơn.',
    whenUp: 'Ảnh hơi mềm, rung nhẹ, hoặc ảnh sẽ thu nhỏ để đăng mạng xã hội.',
    whenDown: 'Ảnh bị lộ nhiễu hạt, da mặt trông "gồ ghề".',
    tip:
        'Chỉ nên tăng khoảng +10 đến +40 và xem ảnh ở 100% (phóng to). Tăng quá sẽ sinh viền sáng quanh vật thể và lộ nhiễu. Ảnh nhòe do rung hoặc lệch nét không thể cứu hoàn toàn.',
  ),
  ParamGuide(
    name: P.grain,
    group: 'Hiệu ứng',
    description:
        'Thêm hạt li ti giống phim analog lên ảnh. Đây là hiệu ứng nghệ thuật, khác với nhiễu thật do cảm biến sinh ra.',
    whenUp:
        'Muốn cảm giác phim, ảnh đen trắng, hoặc che bớt vẻ "quá sạch" của ảnh số.',
    whenDown: 'Giữ 0 cho ảnh sạch, chân dung mịn.',
    tip:
        'Một chút hạt giúp ảnh đã khử nhiễu mạnh trông tự nhiên hơn (đỡ bị bệt).',
  ),
  ParamGuide(
    name: P.denoise,
    group: 'Chi tiết',
    description:
        'Làm mịn nhiễu hạt xấu do cảm biến sinh ra khi chụp thiếu sáng.',
    whenUp:
        'Ảnh chụp đêm/trong nhà, ảnh đã tăng Đổ bóng mạnh, vùng trời tối bị lấm tấm.',
    whenDown: 'Ảnh đã đủ sạch, hoặc cần giữ chi tiết mịn (lông, tóc, vải).',
    tip:
        'Giảm nhiễu quá tay làm da và chi tiết như "tranh sáp". Nên dừng ở khoảng 20–50 và bù lại bằng chút Độ sắc nét hoặc Nhiễu hạt.',
  ),
  ParamGuide(
    name: P.vignette,
    group: 'Hiệu ứng',
    description:
        'Làm tối (hoặc sáng) dần phần rìa ảnh để mắt tập trung vào chủ thể ở giữa.',
    whenUp:
        'Hướng làm tối viền: chân dung, món ăn, ảnh có chủ thể ở giữa.',
    whenDown:
        'Hướng làm sáng viền: hiếm dùng. Giữ 0 khi ảnh đã tối ở góc (vignette của ống kính).',
    tip:
        'Chỉ nên dùng nhẹ (10–25) để không lộ vòng tối. Chiều tăng/giảm có thể khác nhau tùy phiên bản Gallery, hãy xem trước khi lưu.',
  ),
  ParamGuide(
    name: P.dispersion,
    group: 'Hiệu ứng',
    description:
        'Hiệu ứng tách màu ở rìa vật thể (giống quang sai màu/glitch RGB), tạo viền đỏ – xanh lệch nhau.',
    whenUp: 'Ảnh nghệ thuật, cyberpunk, glitch, ảnh đêm neon.',
    whenDown: 'Giữ 0 với mọi ảnh thông thường.',
    tip: 'Chỉ dùng như hiệu ứng sáng tạo ở mức thấp (10–20).',
  ),
  ParamGuide(
    name: P.noise,
    group: 'Hiệu ứng',
    description:
        'Điều chỉnh cường độ của hạt nhiễu hiệu ứng thêm vào ảnh (đi kèm Nhiễu hạt). Tên gọi và cách hoạt động có thể khác nhau giữa các phiên bản Gallery Xiaomi.',
    whenUp: 'Muốn hạt rõ hơn, thô hơn.',
    whenDown: 'Muốn hạt mịn hơn, kín đáo hơn.',
    tip:
        'Nếu Gallery có cả Nhiễu hạt và Độ nhiễu: Nhiễu hạt = lượng/kích thước hạt, Độ nhiễu = độ thô/độ rõ. Thử từng thanh một và xem trước.',
  ),
];

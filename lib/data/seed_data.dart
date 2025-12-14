import '../models/place_category.dart';

class SeedProvince {
  final int id;
  final String name;
  final String description;
  final String? imageAsset;

  const SeedProvince({
    required this.id,
    required this.name,
    required this.description,
    this.imageAsset,
  });
}

class SeedPlace {
  final int id;
  final int provinceId;
  final String name;
  final PlaceCategory category;
  final int popularity;
  final bool family;
  final bool backpacker;
  final bool checkin;
  final String description;
  final String story;
  final String bestTime;
  final String tips;
  final String cautions;
  final String thumbnailAsset;
  final String? mapAsset;
  final List<String> images;

  const SeedPlace({
    required this.id,
    required this.provinceId,
    required this.name,
    required this.category,
    required this.popularity,
    required this.family,
    required this.backpacker,
    required this.checkin,
    required this.description,
    required this.story,
    required this.bestTime,
    required this.tips,
    required this.cautions,
    required this.thumbnailAsset,
    required this.mapAsset,
    required this.images,
  });
}

const _p = 'assets/svg/vietnam_map.jpg';

const seedProvinces = <SeedProvince>[
  SeedProvince(id: 1, name: 'Hà Nội', description: 'Thủ đô nghìn năm văn hiến.'),
  SeedProvince(id: 2, name: 'Đà Nẵng', description: 'Thành phố biển đáng sống.'),
  SeedProvince(id: 3, name: 'TP. Hồ Chí Minh', description: 'Sôi động, hiện đại, đa sắc.'),
  SeedProvince(id: 4, name: 'Quảng Ninh', description: 'Di sản thiên nhiên thế giới.'),
  SeedProvince(id: 5, name: 'Ninh Bình', description: 'Non nước hữu tình, di sản văn hóa.'),
  SeedProvince(id: 6, name: 'Thừa Thiên Huế', description: 'Cố đô, di sản, ẩm thực.'),
  SeedProvince(id: 7, name: 'Quảng Nam', description: 'Phố cổ, biển đẹp, làng nghề.'),
  SeedProvince(id: 8, name: 'Khánh Hòa', description: 'Nha Trang – thiên đường biển.'),
  SeedProvince(id: 9, name: 'Lào Cai', description: 'Sa Pa – núi rừng Tây Bắc.'),
  SeedProvince(id: 10, name: 'Lâm Đồng', description: 'Đà Lạt mộng mơ.'),
  SeedProvince(id: 11, name: 'An Giang', description: 'Miệt vườn, sông nước, Núi Sam.'),
  SeedProvince(id: 12, name: 'Bà Rịa – Vũng Tàu', description: 'Biển gần Sài Gòn, nhiều bãi đẹp.'),
  SeedProvince(id: 13, name: 'Bắc Giang', description: 'Vùng Kinh Bắc, nhiều di tích.'),
  SeedProvince(id: 14, name: 'Bắc Kạn', description: 'Hồ Ba Bể và núi rừng.'),
  SeedProvince(id: 15, name: 'Bạc Liêu', description: 'Đờn ca tài tử, gió biển.'),
  SeedProvince(id: 16, name: 'Bắc Ninh', description: 'Quan họ, làng nghề truyền thống.'),
  SeedProvince(id: 17, name: 'Bến Tre', description: 'Xứ dừa, sông nước miền Tây.'),
  SeedProvince(id: 18, name: 'Bình Định', description: 'Biển Quy Nhơn, võ cổ truyền.'),
  SeedProvince(id: 19, name: 'Bình Dương', description: 'Đô thị năng động, làng nghề.'),
  SeedProvince(id: 20, name: 'Bình Phước', description: 'Vườn quốc gia, cao su, điều.'),
  SeedProvince(id: 21, name: 'Bình Thuận', description: 'Mũi Né – biển và đồi cát.'),
  SeedProvince(id: 22, name: 'Cà Mau', description: 'Đất mũi, rừng ngập mặn.'),
  SeedProvince(id: 23, name: 'Cần Thơ', description: 'Chợ nổi, trung tâm miền Tây.'),
  SeedProvince(id: 24, name: 'Cao Bằng', description: 'Thác Bản Giốc, núi rừng Đông Bắc.'),
  SeedProvince(id: 25, name: 'Đắk Lắk', description: 'Cà phê, Buôn Ma Thuột, thác đẹp.'),
  SeedProvince(id: 26, name: 'Đắk Nông', description: 'Hang động núi lửa, cao nguyên.'),
  SeedProvince(id: 27, name: 'Điện Biên', description: 'Lịch sử hào hùng, núi rừng Tây Bắc.'),
  SeedProvince(id: 28, name: 'Đồng Nai', description: 'Rừng, hồ, điểm đến ngoại ô.'),
  SeedProvince(id: 29, name: 'Đồng Tháp', description: 'Mùa nước nổi, làng hoa.'),
  SeedProvince(id: 30, name: 'Gia Lai', description: 'Biển hồ, cao nguyên lộng gió.'),
  SeedProvince(id: 31, name: 'Hà Giang', description: 'Cao nguyên đá, mùa hoa.'),
  SeedProvince(id: 32, name: 'Hà Nam', description: 'Tâm linh, làng nghề, đồng quê.'),
  SeedProvince(id: 33, name: 'Hà Tĩnh', description: 'Biển, núi, nhiều danh thắng.'),
  SeedProvince(id: 34, name: 'Hải Dương', description: 'Văn hóa – lịch sử vùng đồng bằng.'),
  SeedProvince(id: 35, name: 'Hải Phòng', description: 'Thành phố cảng, Cát Bà.'),
  SeedProvince(id: 36, name: 'Hậu Giang', description: 'Sông nước, miệt vườn.'),
  SeedProvince(id: 37, name: 'Hòa Bình', description: 'Hồ Hòa Bình, văn hóa Mường.'),
  SeedProvince(id: 38, name: 'Hưng Yên', description: 'Phố Hiến, đặc sản nhãn.'),
  SeedProvince(id: 39, name: 'Kiên Giang', description: 'Phú Quốc, Hà Tiên, biển đảo.'),
  SeedProvince(id: 40, name: 'Kon Tum', description: 'Nhà rông, cao nguyên, sông suối.'),
  SeedProvince(id: 41, name: 'Lai Châu', description: 'Đèo đẹp, núi rừng Tây Bắc.'),
  SeedProvince(id: 42, name: 'Lạng Sơn', description: 'Cửa khẩu, núi đá vôi.'),
  SeedProvince(id: 43, name: 'Long An', description: 'Gần TP.HCM, đồng bằng sông nước.'),
  SeedProvince(id: 44, name: 'Nam Định', description: 'Nhà thờ, biển, văn hóa đồng bằng.'),
  SeedProvince(id: 45, name: 'Nghệ An', description: 'Quê Bác, biển Cửa Lò, núi rừng.'),
  SeedProvince(id: 46, name: 'Ninh Thuận', description: 'Nắng gió, vườn nho, biển.'),
  SeedProvince(id: 47, name: 'Phú Thọ', description: 'Đất Tổ, nhiều lễ hội.'),
  SeedProvince(id: 48, name: 'Phú Yên', description: 'Gành Đá Đĩa, biển xanh.'),
  SeedProvince(id: 49, name: 'Quảng Bình', description: 'Phong Nha – Kẻ Bàng, hang động.'),
  SeedProvince(id: 50, name: 'Quảng Ngãi', description: 'Lý Sơn, biển đảo, văn hóa miền Trung.'),
  SeedProvince(id: 51, name: 'Quảng Trị', description: 'Di tích lịch sử, biển Cửa Việt.'),
  SeedProvince(id: 52, name: 'Sóc Trăng', description: 'Chùa Khmer, ẩm thực miền Tây.'),
  SeedProvince(id: 53, name: 'Sơn La', description: 'Mộc Châu, núi rừng Tây Bắc.'),
  SeedProvince(id: 54, name: 'Tây Ninh', description: 'Núi Bà Đen, tâm linh.'),
  SeedProvince(id: 55, name: 'Thái Bình', description: 'Biển, làng nghề, đồng quê.'),
  SeedProvince(id: 56, name: 'Thái Nguyên', description: 'Đồi chè, hồ Núi Cốc.'),
  SeedProvince(id: 57, name: 'Thanh Hóa', description: 'Biển Sầm Sơn, di tích.'),
  SeedProvince(id: 58, name: 'Tiền Giang', description: 'Miệt vườn, chợ nổi.'),
  SeedProvince(id: 59, name: 'Trà Vinh', description: 'Văn hóa Khmer, sông nước.'),
  SeedProvince(id: 60, name: 'Tuyên Quang', description: 'Núi rừng, hồ, lịch sử.'),
  SeedProvince(id: 61, name: 'Vĩnh Long', description: 'Sông nước, cù lao.'),
  SeedProvince(id: 62, name: 'Vĩnh Phúc', description: 'Tam Đảo, nghỉ dưỡng gần Hà Nội.'),
  SeedProvince(id: 63, name: 'Yên Bái', description: 'Mù Cang Chải, ruộng bậc thang.'),
];

const _featuredSeedPlaces = <SeedPlace>[
  SeedPlace(
    id: 1001,
    provinceId: 1,
    name: 'Văn Miếu – Quốc Tử Giám',
    category: PlaceCategory.historical,
    popularity: 5,
    family: true,
    backpacker: true,
    checkin: true,
    description: 'Quần thể di tích tiêu biểu của Hà Nội, gắn với truyền thống hiếu học.',
    story: 'Xây dựng năm 1070, là trường đại học đầu tiên của Việt Nam.',
    bestTime: 'Sáng sớm hoặc chiều mát.',
    tips: 'Trang phục lịch sự, đi ngày thường để vắng.',
    cautions: 'Giữ trật tự và vệ sinh.',
    thumbnailAsset: _p,
    mapAsset: _p,
    images: [_p, _p],
  ),
  SeedPlace(
    id: 1002,
    provinceId: 1,
    name: 'Hồ Hoàn Kiếm',
    category: PlaceCategory.entertainment,
    popularity: 5,
    family: true,
    backpacker: true,
    checkin: true,
    description: 'Biểu tượng trung tâm Hà Nội, không gian đi bộ cuối tuần.',
    story: 'Gắn với truyền thuyết trả gươm.',
    bestTime: 'Chiều tối, cuối tuần.',
    tips: 'Đi bộ quanh hồ và ghé đền Ngọc Sơn.',
    cautions: 'Giữ đồ cá nhân nơi đông người.',
    thumbnailAsset: _p,
    mapAsset: _p,
    images: [_p],
  ),
  SeedPlace(
    id: 2001,
    provinceId: 2,
    name: 'Bà Nà Hills',
    category: PlaceCategory.entertainment,
    popularity: 5,
    family: true,
    backpacker: false,
    checkin: true,
    description: 'Khu du lịch trên núi, nổi tiếng với Cầu Vàng.',
    story: 'Từ khu nghỉ mát thời Pháp, nay là tổ hợp giải trí.',
    bestTime: 'Tháng 3–9, đi sớm để tránh đông.',
    tips: 'Mang áo khoác mỏng vì nhiệt độ thay đổi.',
    cautions: 'Sương mù có thể dày, xem dự báo trước.',
    thumbnailAsset: _p,
    mapAsset: _p,
    images: [_p, _p, _p],
  ),
  SeedPlace(
    id: 2002,
    provinceId: 2,
    name: 'Bãi biển Mỹ Khê',
    category: PlaceCategory.sea,
    popularity: 5,
    family: true,
    backpacker: true,
    checkin: true,
    description: 'Bãi biển đẹp, cát mịn, nhiều dịch vụ.',
    story: 'Một trong những bãi biển nổi tiếng của miền Trung.',
    bestTime: 'Sáng sớm hoặc chiều muộn.',
    tips: 'Thử hải sản ven biển.',
    cautions: 'Tắm đúng khu vực an toàn.',
    thumbnailAsset: _p,
    mapAsset: _p,
    images: [_p],
  ),
  SeedPlace(
    id: 4001,
    provinceId: 4,
    name: 'Vịnh Hạ Long',
    category: PlaceCategory.nature,
    popularity: 5,
    family: true,
    backpacker: true,
    checkin: true,
    description: 'Di sản thiên nhiên thế giới với hàng nghìn đảo đá vôi.',
    story: 'Gắn với truyền thuyết Rồng tạo nên kỳ quan.',
    bestTime: 'Tháng 3–5 và 9–11.',
    tips: 'Chọn tour 2N1Đ nếu muốn trải nghiệm sâu.',
    cautions: 'Tránh mùa bão (thường 6–8).',
    thumbnailAsset: _p,
    mapAsset: _p,
    images: [_p, _p],
  ),
  SeedPlace(
    id: 5001,
    provinceId: 5,
    name: 'Tràng An',
    category: PlaceCategory.nature,
    popularity: 5,
    family: true,
    backpacker: true,
    checkin: true,
    description: 'Danh thắng sông nước, hang động, núi đá vôi.',
    story: 'Di sản hỗn hợp thế giới.',
    bestTime: 'Mùa xuân và đầu hè.',
    tips: 'Mang nón và nước uống.',
    cautions: 'Không xả rác.',
    thumbnailAsset: _p,
    mapAsset: _p,
    images: [_p],
  ),
  SeedPlace(
    id: 6001,
    provinceId: 6,
    name: 'Đại Nội Huế',
    category: PlaceCategory.historical,
    popularity: 5,
    family: true,
    backpacker: true,
    checkin: true,
    description: 'Quần thể di tích cố đô Huế, kiến trúc triều Nguyễn.',
    story: 'Trung tâm quyền lực của triều Nguyễn.',
    bestTime: 'Sáng sớm hoặc chiều mát.',
    tips: 'Mang giày êm, đi theo lộ trình để đỡ mệt.',
    cautions: 'Mùa hè nắng nóng, chuẩn bị mũ/kem chống nắng.',
    thumbnailAsset: _p,
    mapAsset: _p,
    images: [_p, _p],
  ),
  SeedPlace(
    id: 7001,
    provinceId: 7,
    name: 'Phố cổ Hội An',
    category: PlaceCategory.historical,
    popularity: 5,
    family: true,
    backpacker: true,
    checkin: true,
    description: 'Đô thị cổ, đèn lồng rực rỡ, ẩm thực phong phú.',
    story: 'Từng là thương cảng sầm uất thế kỷ 16–17.',
    bestTime: 'Chiều tối, đặc biệt đêm rằm.',
    tips: 'Đi bộ, tham quan nhà cổ, thử cao lầu.',
    cautions: 'Tránh nắng gắt, giữ ví nơi đông.',
    thumbnailAsset: _p,
    mapAsset: _p,
    images: [_p, _p],
  ),
  SeedPlace(
    id: 9001,
    provinceId: 9,
    name: 'Sa Pa',
    category: PlaceCategory.nature,
    popularity: 5,
    family: true,
    backpacker: true,
    checkin: true,
    description: 'Thị trấn mờ sương, ruộng bậc thang và bản làng.',
    story: 'Nổi tiếng với văn hóa dân tộc và cảnh sắc Tây Bắc.',
    bestTime: 'Tháng 9–11 hoặc 3–5.',
    tips: 'Mang áo ấm, thử trekking bản Cát Cát.',
    cautions: 'Đường đèo quanh co, chú ý an toàn.',
    thumbnailAsset: _p,
    mapAsset: _p,
    images: [_p],
  ),
  SeedPlace(
    id: 10001,
    provinceId: 10,
    name: 'Hồ Xuân Hương',
    category: PlaceCategory.nature,
    popularity: 4,
    family: true,
    backpacker: true,
    checkin: true,
    description: 'Trái tim của Đà Lạt, không khí mát mẻ.',
    story: 'Hồ nằm giữa trung tâm thành phố.',
    bestTime: 'Sáng sớm hoặc tối.',
    tips: 'Đi dạo/đạp vịt quanh hồ.',
    cautions: 'Trời lạnh về đêm, mang áo khoác.',
    thumbnailAsset: _p,
    mapAsset: _p,
    images: [_p],
  ),
];

final List<SeedPlace> seedPlaces = _buildSeedPlaces();

class _PlaceTemplate {
  final String name;
  final PlaceCategory category;
  final int popularity;
  final bool family;
  final bool backpacker;
  final bool checkin;

  const _PlaceTemplate({
    required this.name,
    required this.category,
    required this.popularity,
    required this.family,
    required this.backpacker,
    required this.checkin,
  });
}

const _templates = <_PlaceTemplate>[
  _PlaceTemplate(
    name: 'Công viên trung tâm',
    category: PlaceCategory.entertainment,
    popularity: 4,
    family: true,
    backpacker: true,
    checkin: true,
  ),
  _PlaceTemplate(
    name: 'Chợ đêm & phố ẩm thực',
    category: PlaceCategory.entertainment,
    popularity: 4,
    family: true,
    backpacker: true,
    checkin: true,
  ),
  _PlaceTemplate(
    name: 'Bảo tàng địa phương',
    category: PlaceCategory.historical,
    popularity: 3,
    family: true,
    backpacker: true,
    checkin: false,
  ),
  _PlaceTemplate(
    name: 'Di tích lịch sử nổi bật',
    category: PlaceCategory.historical,
    popularity: 4,
    family: true,
    backpacker: true,
    checkin: true,
  ),
  _PlaceTemplate(
    name: 'Chùa/đền linh thiêng',
    category: PlaceCategory.spiritual,
    popularity: 4,
    family: true,
    backpacker: false,
    checkin: true,
  ),
  _PlaceTemplate(
    name: 'Khu sinh thái & trải nghiệm thiên nhiên',
    category: PlaceCategory.nature,
    popularity: 4,
    family: true,
    backpacker: true,
    checkin: true,
  ),
  _PlaceTemplate(
    name: 'Hồ/đầm – điểm dã ngoại',
    category: PlaceCategory.nature,
    popularity: 3,
    family: true,
    backpacker: true,
    checkin: true,
  ),
  _PlaceTemplate(
    name: 'Làng nghề truyền thống',
    category: PlaceCategory.historical,
    popularity: 3,
    family: true,
    backpacker: true,
    checkin: false,
  ),
  _PlaceTemplate(
    name: 'Điểm check-in nổi tiếng',
    category: PlaceCategory.entertainment,
    popularity: 5,
    family: true,
    backpacker: true,
    checkin: true,
  ),
  _PlaceTemplate(
    name: 'Biển/bờ kè – ngắm hoàng hôn',
    category: PlaceCategory.sea,
    popularity: 4,
    family: true,
    backpacker: true,
    checkin: true,
  ),
];

List<SeedPlace> _buildSeedPlaces() {
  final out = <SeedPlace>[..._featuredSeedPlaces];

  for (final prov in seedProvinces) {
    final existingCount = out.where((p) => p.provinceId == prov.id).length;
    for (var i = existingCount; i < 10; i++) {
      final t = _templates[i % _templates.length];
      final ordinal = i + 1;
      final placeId = prov.id * 100000 + ordinal;

      out.add(
        SeedPlace(
          id: placeId,
          provinceId: prov.id,
          name: '${t.name} (${prov.name}) #$ordinal',
          category: t.category,
          popularity: t.popularity,
          family: t.family,
          backpacker: t.backpacker,
          checkin: t.checkin,
          description:
              'Gợi ý địa điểm tại ${prov.name}: ${t.name.toLowerCase()}. Phù hợp để khám phá theo lịch trình ngắn, trải nghiệm văn hóa – ẩm thực địa phương.',
          story:
              'Điểm đến được tổng hợp theo danh mục du lịch phổ biến tại ${prov.name}. Bạn có thể kết hợp nhiều điểm trong 1 ngày để tối ưu thời gian di chuyển.',
          bestTime: 'Sáng sớm hoặc chiều mát. Nếu đi cuối tuần nên đi sớm để tránh đông.',
          tips:
              'Mang nước uống, sạc dự phòng. Nếu đi cùng gia đình nên ưu tiên khung giờ 8–10h hoặc 15–17h. Hỏi giá trước khi mua/thuê dịch vụ.',
          cautions:
              'Giữ gìn vệ sinh, không xả rác. Cẩn thận tư trang nơi đông người. Tôn trọng nội quy nếu là khu di tích/tâm linh.',
          thumbnailAsset: _p,
          mapAsset: _p,
          images: const [_p],
        ),
      );
    }
  }

  return out;
}

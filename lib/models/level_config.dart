enum LevelEnvironment {
  basic,
  windyValley,
  diggerOutpost,
  toxicMarsh,
  climateCore,
  eclipseGate,
}

class LevelConfig {
  final int number;
  final String name;
  final String subtitle;
  final String icon;
  final String description;
  final String mechanic;
  final String strategy;
  final bool unlocked;
  final LevelEnvironment environment;
  final List<String> allowedPlantIds;
  final int lockedBackColumns;

  const LevelConfig({
    required this.number,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.description,
    required this.mechanic,
    required this.strategy,
    required this.unlocked,
    required this.environment,
    this.allowedPlantIds = const [],
    this.lockedBackColumns = 0,
  });
}

const LevelConfig normalBattleLevel = LevelConfig(
  number: 0,
  name: 'Màn Thường',
  subtitle: 'Classic Yard',
  icon: '🌱',
  description:
      'Sân thường để thử đội hình, không có cơ chế môi trường đặc biệt.',
  mechanic: 'Không có gió lốc, bùn lầy hay hiệu ứng map riêng.',
  strategy:
      'Dùng để luyện đặt cây, fusion và làm quen nhịp zombie cơ bản.',
  unlocked: true,
  environment: LevelEnvironment.basic,
);

const LevelConfig windyValleyLevel = LevelConfig(
  number: 1,
  name: 'Thung Lũng Cuồng Phong',
  subtitle: 'Windy Valley',
  icon: '🌪️',
  description:
      'Một thung lũng liên tục nổi gió, ép người chơi khóa chân zombie cảm tử trước khi chúng lao vào đội hình.',
  mechanic:
      'Cứ 15 giây, gió lốc quét qua 1 hàng trong 6 giây. Đạn thường trên hàng đó bay chậm 50%, zombie chạy nhanh hơn. Đạn hệ Gió bay ổn định và hất lùi mạnh hơn.',
  strategy:
      'Ưu tiên Blover kết hợp Snow Pea để tạo Bão Tuyết, đóng băng Kamikaze trước khi chúng kịp nổ.',
  unlocked: true,
  environment: LevelEnvironment.windyValley,
  allowedPlantIds: ['p1', 'p2', 'p3', 'p4', 'p8'],
);

const LevelConfig diggerOutpostLevel = LevelConfig(
  number: 2,
  name: 'Hầm Mỏ Địa Đạo',
  subtitle: "Digger's Outpost",
  icon: '⛏️',
  description:
      'Một tiền đồn bị đào nát. Ba cột sau bị đá cứng khóa, khiến người chơi không thể giấu kinh tế quá sâu.',
  mechanic:
      'Ba cột gần nhà bị khóa bởi đá cứng. Digger xuất hiện sớm hơn, đi ngầm và trồi lên sau tuyến phòng thủ.',
  strategy:
      'Đưa Sunflower lên giữa sân, dùng Bàn tay để dời cây khi có dấu đường hầm, và chuẩn bị Toxic Nut để chặn Digger.',
  unlocked: true,
  environment: LevelEnvironment.diggerOutpost,
  allowedPlantIds: ['p1', 'p2', 'p3', 'p4', 'p6', 'p7'],
  lockedBackColumns: 3,
);

const LevelConfig toxicMarshLevel = LevelConfig(
  number: 3,
  name: 'Đầm Lầy Thử Nghiệm',
  subtitle: 'Toxic & Electric Focus',
  icon: '☣️',
  description:
      'Một bãi thử nhiễm độc, nơi vũng bùn vừa là mối nguy cho cây vừa là nguồn tẩm độc miễn phí cho đạn thường.',
  mechanic:
      'Mỗi trận có 4-5 vũng bùn độc màu tím. Cây đứng trên bùn bị rút máu dần, nhưng đạn thường bay ngang qua bùn sẽ được tẩm Độc.',
  strategy:
      'Không trồng trực tiếp lên bùn. Đặt Peashooter phía sau để lấy buff Độc, rồi bồi Lửa để kích hoạt Khói Độc phá cụm Shaman.',
  unlocked: true,
  environment: LevelEnvironment.toxicMarsh,
  allowedPlantIds: ['p1', 'p2', 'p3', 'p4', 'p5', 'p6', 'p7'],
);

const LevelConfig climateCoreLevel = LevelConfig(
  number: 4,
  name: 'Lõi Khí Hậu Hỗn Loạn',
  subtitle: 'Superconduct Arena',
  icon: '⚡❄️',
  description:
      'Một lõi khí hậu luân phiên giữa sân băng và bão sét, biến tốc độ và vị trí cây thành bài toán sinh tồn.',
  mechanic:
      'Cứ 30 giây đổi trạng thái. Sân Băng làm zombie nhanh hơn x1.5. Bão Sét đánh ngẫu nhiên xuống ô, choáng zombie và làm cây tạm ngừng bắn 2 giây.',
  strategy:
      'Dùng Điện + Băng để kích hoạt Siêu Dẫn phá giáp Bucket/Door, và dùng Bàn tay né Kamikaze trong lúc bão sét.',
  unlocked: true,
  environment: LevelEnvironment.climateCore,
  allowedPlantIds: ['p1', 'p2', 'p3', 'p4', 'p5', 'p6', 'p8'],
);

const LevelConfig eclipseGateLevel = LevelConfig(
  number: 5,
  name: 'Cổng Không Gian Nhật Thực',
  subtitle: 'Boss Fight Prototype',
  icon: '🌌',
  description:
      'Màn cuối thử nghiệm áp lực tổng hợp: zombie đặc biệt xuất hiện dày hơn, còn khí quyển Nhật Thực làm cây tự nhiên và Ánh Sáng bị chậm nhịp.',
  mechanic:
      'Cây tự nhiên và cây Ánh Sáng bắn chậm hơn 30%. Cây Bóng Tối và Độc giữ nguyên công lực. Màn này đang là bản prototype trước khi thêm boss 2x2.',
  strategy:
      'Sống sót qua đợt đệ bằng Bàn tay/Xẻng, tích Sun để ghép Bóng Tối + Ánh Sáng và dùng Nhật Thực mở cửa sổ phản công.',
  unlocked: true,
  environment: LevelEnvironment.eclipseGate,
);

const List<LevelConfig> levelConfigs = [
  windyValleyLevel,
  diggerOutpostLevel,
  toxicMarshLevel,
  climateCoreLevel,
  eclipseGateLevel,
];

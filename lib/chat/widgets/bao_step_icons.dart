import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../theme/workbench_theme.dart' show themeColors;
import '../chat_models.dart';

/// BaoCode 专属步骤图标类型：统一 10×10 像素点阵、一格一笔，呼应品牌包子和字标。
enum BaoStepIconKind {
  /// 连续步骤折叠父图标（品牌包子）。
  foldSteps,

  /// 普通终端命令（像素圆角窗 + `>_`）。
  command,

  /// 后台终端命令（窗口右上角缺一格，亮一个运行块）。
  backgroundCommand,

  /// 读取文件（像素折角页 + 两行字）。
  read,

  /// 搜索与内容匹配（像素镜片 + 斜柄）。
  search,

  /// 列出目录（退阶页签文件夹）。
  listDir,

  /// 技能与通用内置工具（三个像素方格 + 一颗像素菱形）。
  skill,

  /// MCP 与外部连接（像素插头）。
  mcp,

  /// 网页与浏览器操作（像素地球）。
  web,

  /// 错误（像素环 + 感叹号）。
  failed,
}

/// BaoCode 步骤图标映射逻辑。
BaoStepIconKind baoStepIconKind(
  ToolKind kind, {
  String? tool,
  required ToolStatus status,
}) {
  if (status == ToolStatus.failed) return BaoStepIconKind.failed;
  if (tool == 'ToolSearch' || tool == 'McpResource') {
    return BaoStepIconKind.mcp;
  }
  return switch (kind) {
    ToolKind.read => BaoStepIconKind.read,
    ToolKind.search || ToolKind.grep => BaoStepIconKind.search,
    ToolKind.listDir => BaoStepIconKind.listDir,
    ToolKind.mcp => BaoStepIconKind.mcp,
    ToolKind.web || ToolKind.browser => BaoStepIconKind.web,
    ToolKind.command => BaoStepIconKind.command,
    _ => BaoStepIconKind.skill,
  };
}

/// 标记当前子树处于展开的连续步骤竖线组中，供子步骤切换为无前缀的树内紧凑样式。
class StepTreeScope extends InheritedWidget {
  const StepTreeScope({
    super.key,
    this.inTree = true,
    required super.child,
  });

  final bool inTree;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StepTreeScope>()?.inTree ??
      false;

  @override
  bool updateShouldNotify(StepTreeScope oldWidget) =>
      inTree != oldWidget.inTree;
}

/// 连续步骤展开后左侧对齐父图标中心的 1px 贯穿竖线与统一子项缩进容器。
class StepTreeRail extends StatelessWidget {
  const StepTreeRail({
    super.key,
    required this.child,
    this.topInset = 0,
    this.bottomInset = 0,
  });

  final Widget child;
  final double topInset;
  final double bottomInset;

  /// 父级 16px 图标中心点（`x = 8`）。
  static const double railCenterX = 8.0;

  /// 子步骤相对主列的统一左缩进（对齐父级文字起始位置）。
  static const double childIndent = 21.0;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _StepTreeRailPainter(
        color: AppColors.partBorder,
        x: railCenterX,
        topInset: topInset,
        bottomInset: bottomInset,
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: childIndent),
        child: StepTreeScope(child: child),
      ),
    );
  }
}

class _StepTreeRailPainter extends CustomPainter {
  const _StepTreeRailPainter({
    required this.color,
    required this.x,
    required this.topInset,
    required this.bottomInset,
  });

  final Color color;
  final double x;
  final double topInset;
  final double bottomInset;

  @override
  void paint(Canvas canvas, Size size) {
    final endY = size.height - bottomInset;
    if (endY <= topInset) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.15
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(x, topInset), Offset(x, endY), paint);
  }

  @override
  bool shouldRepaint(_StepTreeRailPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.x != x ||
      oldDelegate.topInset != topInset ||
      oldDelegate.bottomInset != bottomInset;
}

/// 渲染单枚 10×10 点阵 BaoCode 步骤图标。
class BaoStepIcon extends StatelessWidget {
  const BaoStepIcon(
    this.kind, {
    super.key,
    this.color,
    this.size = 15,
  });

  final BaoStepIconKind kind;
  final Color? color;
  final double size;

  /// 后台命令使用的暖琥珀色，复用主题事件色。
  static Color get amberColor => themeColors['symbolIcon.eventForeground'];

  /// 失败或超时步骤使用的主题错误色。
  static Color get errorColor => themeColors['errorForeground'];

  @override
  Widget build(BuildContext context) {
    final resolved =
        color ??
        switch (kind) {
          BaoStepIconKind.failed => errorColor,
          BaoStepIconKind.backgroundCommand => amberColor,
          _ => AppColors.textMuted,
        };
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _BaoStepIconPainter(
          kind: kind,
          color: resolved,
          // 格子边缘要对齐物理像素，画布才知道一格在屏幕上占几个点。
          devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
        ),
      ),
    );
  }
}

/// 10×10 像素网格图标的点阵数据，每一行代表一行 1 像素宽的格子。
final Map<BaoStepIconKind, List<String>> _baoPixelGlyphs = {
  BaoStepIconKind.foldSteps: [
    '..######..',
    '.#......#.',
    '#........#',
    '#..#..#..#',
    '#........#',
    '#........#',
    '.########.',
  ],
  BaoStepIconKind.command: [
    '.########.',
    '#........#',
    '#.#......#',
    '#..#.....#',
    '#.#..###.#',
    '#........#',
    '.########.',
  ],
  BaoStepIconKind.backgroundCommand: [
    '........##',
    '.######.##',
    '#.........',
    '#.#......#',
    '#..#.....#',
    '#.#..###.#',
    '#........#',
    '.########.',
  ],
  BaoStepIconKind.read: [
    '.#####..',
    '#....##.',
    '#....#.#',
    '#....###',
    '#......#',
    '#.####.#',
    '#......#',
    '#.###..#',
    '#......#',
    '.######.',
  ],
  BaoStepIconKind.search: [
    '..###....',
    '.#...#...',
    '#.....#..',
    '#.....#..',
    '#.....#..',
    '.#...#...',
    '..###.##.',
    '......###',
    '.......##',
  ],
  BaoStepIconKind.listDir: [
    '.###......',
    '#...#####.',
    '#........#',
    '##########',
    '#........#',
    '#........#',
    '#........#',
    '.########.',
  ],
  BaoStepIconKind.skill: [
    '####..#...',
    '#..#.#.#..',
    '#..##...#.',
    '####.#.#..',
    '......#...',
    '..........',
    '####..####',
    '#..#..#..#',
    '#..#..#..#',
    '####..####',
  ],
  BaoStepIconKind.mcp: [
    '.#...#.',
    '.#...#.',
    '#######',
    '#.....#',
    '#.....#',
    '.#...#.',
    '..###..',
    '...#...',
    '...#...',
  ],
  BaoStepIconKind.web: [
    '..#####..',
    '.#..#..#.',
    '#..#.#..#',
    '#..#.#..#',
    '#########',
    '#..#.#..#',
    '#..#.#..#',
    '.#..#..#.',
    '..#####..',
  ],
  BaoStepIconKind.failed: [
    '..#####..',
    '.#.....#.',
    '#...#...#',
    '#...#...#',
    '#...#...#',
    '#.......#',
    '#...#...#',
    '.#.....#.',
    '..#####..',
  ],
};

/// 返回点阵在每个图标 10×10 网格内的对齐偏移，使得图标居中。
Rect _baoPixelBounds(BaoStepIconKind kind) {
  final rows = _baoPixelGlyphs[kind]!;
  final w = rows[0].length, h = rows.length;
  final left = (10 - w) / 2, top = (10 - h) / 2;
  return Rect.fromLTWH(left, top, w.toDouble(), h.toDouble());
}

class _BaoStepIconPainter extends CustomPainter {
  const _BaoStepIconPainter({
    required this.kind,
    required this.color,
    required this.devicePixelRatio,
  });

  final BaoStepIconKind kind;
  final Color color;
  final double devicePixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    final dpr = devicePixelRatio > 0 ? devicePixelRatio : 1.0;
    // 一格在屏幕上占多少物理像素：15px 图标 / 10 格，再乘缩放比。
    final cell = size.width * dpr / 10.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = false;

    final rows = _baoPixelGlyphs[kind]!;
    final bounds = _baoPixelBounds(kind);

    // 单位换成物理像素，格子边缘取整后落在整点上，不受 1.25× 这类缩放影响。
    canvas.save();
    canvas.scale(1.0 / dpr);
    for (int y = 0; y < rows.length; y++) {
      final row = rows[y];
      int x = 0;
      while (x < row.length) {
        if (row[x] != '#') {
          x++;
          continue;
        }
        int end = x;
        while (end < row.length && row[end] == '#') {
          end++;
        }
        final rect = Rect.fromLTRB(
          ((bounds.left + x) * cell).roundToDouble(),
          ((bounds.top + y) * cell).roundToDouble(),
          ((bounds.left + end) * cell).roundToDouble(),
          ((bounds.top + y + 1) * cell).roundToDouble(),
        );
        canvas.drawRect(rect, paint);
        x = end;
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BaoStepIconPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.color != color ||
      oldDelegate.devicePixelRatio != devicePixelRatio;
}

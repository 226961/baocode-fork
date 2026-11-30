import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../theme/workbench_theme.dart' show themeColors;
import '../chat_models.dart';

/// BaoCode 专属步骤图标类型：统一采用 16x16 阶梯切角轮廓，呼应品牌包子图形。
enum BaoStepIconKind {
  /// 连续步骤折叠父图标（切角小包子）。
  foldSteps,

  /// 普通终端命令（切角终端框 `>_`）。
  command,

  /// 后台终端命令（右上角带独立运行块）。
  backgroundCommand,

  /// 读取文件（折角文档 + 双代码横杠）。
  read,

  /// 搜索与内容匹配（八角切面放大镜）。
  search,

  /// 列出目录（阶梯切角文件夹）。
  listDir,

  /// 技能与通用内置工具（三方格 + 菱形像素星）。
  skill,

  /// MCP 与外部连接（双阶梯互扣插槽）。
  mcp,

  /// 网页与浏览器操作（切角经纬框）。
  web,

  /// 错误（切角感叹框）。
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

/// 渲染单枚 16x16 BaoCode 切角步骤图标。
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
        painter: _BaoStepIconPainter(kind: kind, color: resolved),
      ),
    );
  }
}

class _BaoStepIconPainter extends CustomPainter {
  const _BaoStepIconPainter({required this.kind, required this.color});

  final BaoStepIconKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 16.0;
    canvas.save();
    canvas.scale(scale, scale);

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.32
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    switch (kind) {
      case BaoStepIconKind.foldSteps:
        final bun = Path()
          ..moveTo(4.5, 3.2)
          ..lineTo(11.5, 3.2)
          ..lineTo(13.5, 5.5)
          ..lineTo(13.5, 12.5)
          ..lineTo(2.5, 12.5)
          ..lineTo(2.5, 5.5)
          ..close();
        canvas.drawPath(bun, stroke);
        canvas.drawRect(const Rect.fromLTWH(5.2, 7.4, 1.6, 1.6), fill);
        canvas.drawRect(const Rect.fromLTWH(9.2, 7.4, 1.6, 1.6), fill);

      case BaoStepIconKind.command:
        final frame = Path()
          ..moveTo(3.5, 2.5)
          ..lineTo(12.5, 2.5)
          ..lineTo(14.0, 4.0)
          ..lineTo(14.0, 12.0)
          ..lineTo(12.5, 13.5)
          ..lineTo(3.5, 13.5)
          ..lineTo(2.0, 12.0)
          ..lineTo(2.0, 4.0)
          ..close();
        final prompt = Path()
          ..moveTo(5.0, 6.2)
          ..lineTo(7.0, 8.0)
          ..lineTo(5.0, 9.8);
        canvas.drawPath(frame, stroke);
        canvas.drawPath(prompt, stroke);
        canvas.drawLine(
          const Offset(8.6, 9.8),
          const Offset(11.0, 9.8),
          stroke,
        );

      case BaoStepIconKind.backgroundCommand:
        final frame = Path()
          ..moveTo(9.5, 2.5)
          ..lineTo(3.5, 2.5)
          ..lineTo(2.0, 4.0)
          ..lineTo(2.0, 12.0)
          ..lineTo(3.5, 13.5)
          ..lineTo(12.5, 13.5)
          ..lineTo(14.0, 12.0)
          ..lineTo(14.0, 7.0);
        final prompt = Path()
          ..moveTo(5.0, 6.5)
          ..lineTo(6.8, 8.2)
          ..lineTo(5.0, 9.9);
        canvas.drawPath(frame, stroke);
        canvas.drawPath(prompt, stroke);
        canvas.drawRect(const Rect.fromLTWH(11.2, 2.2, 2.6, 2.6), fill);

      case BaoStepIconKind.read:
        final sheet = Path()
          ..moveTo(3.5, 2.0)
          ..lineTo(10.0, 2.0)
          ..lineTo(13.0, 5.0)
          ..lineTo(13.0, 14.0)
          ..lineTo(3.5, 14.0)
          ..close();
        final fold = Path()
          ..moveTo(9.8, 2.2)
          ..lineTo(9.8, 5.2)
          ..lineTo(12.8, 5.2);
        canvas.drawPath(sheet, stroke);
        canvas.drawPath(fold, stroke);
        canvas.drawLine(
          const Offset(5.8, 8.2),
          const Offset(10.6, 8.2),
          stroke,
        );
        canvas.drawLine(
          const Offset(5.8, 10.8),
          const Offset(9.2, 10.8),
          stroke,
        );

      case BaoStepIconKind.search:
        final lens = Path()
          ..moveTo(5.2, 2.5)
          ..lineTo(9.3, 2.5)
          ..lineTo(11.5, 4.7)
          ..lineTo(11.5, 8.8)
          ..lineTo(9.3, 11.0)
          ..lineTo(5.2, 11.0)
          ..lineTo(3.0, 8.8)
          ..lineTo(3.0, 4.7)
          ..close();
        canvas.drawPath(lens, stroke);
        canvas.drawLine(
          const Offset(10.6, 10.6),
          const Offset(13.6, 13.6),
          stroke,
        );

      case BaoStepIconKind.listDir:
        final folder = Path()
          ..moveTo(2.0, 3.5)
          ..lineTo(6.2, 3.5)
          ..lineTo(7.8, 5.2)
          ..lineTo(14.0, 5.2)
          ..lineTo(14.0, 13.0)
          ..lineTo(2.0, 13.0)
          ..close();
        canvas.drawPath(folder, stroke);

      case BaoStepIconKind.skill:
        canvas.drawRect(const Rect.fromLTWH(2.5, 2.5, 4.2, 4.2), stroke);
        canvas.drawRect(const Rect.fromLTWH(2.5, 9.3, 4.2, 4.2), stroke);
        canvas.drawRect(const Rect.fromLTWH(9.3, 9.3, 4.2, 4.2), stroke);
        canvas.save();
        canvas.translate(11.55, 4.25);
        canvas.rotate(math.pi / 4);
        canvas.drawRect(const Rect.fromLTWH(-1.75, -1.75, 3.5, 3.5), stroke);
        canvas.restore();

      case BaoStepIconKind.mcp:
        final left = Path()
          ..moveTo(6.5, 3.0)
          ..lineTo(3.0, 3.0)
          ..lineTo(3.0, 9.5)
          ..lineTo(6.5, 9.5);
        final right = Path()
          ..moveTo(9.5, 6.5)
          ..lineTo(13.0, 6.5)
          ..lineTo(13.0, 13.0)
          ..lineTo(9.5, 13.0);
        canvas.drawPath(left, stroke);
        canvas.drawPath(right, stroke);
        canvas.drawLine(
          const Offset(6.0, 8.0),
          const Offset(10.0, 8.0),
          stroke,
        );

      case BaoStepIconKind.web:
        final oct = Path()
          ..moveTo(5.0, 2.2)
          ..lineTo(11.0, 2.2)
          ..lineTo(13.8, 5.0)
          ..lineTo(13.8, 11.0)
          ..lineTo(11.0, 13.8)
          ..lineTo(5.0, 13.8)
          ..lineTo(2.2, 11.0)
          ..lineTo(2.2, 5.0)
          ..close();
        final meridianLeft = Path()
          ..moveTo(6.8, 2.4)
          ..lineTo(5.6, 8.0)
          ..lineTo(6.8, 13.6);
        final meridianRight = Path()
          ..moveTo(9.2, 2.4)
          ..lineTo(10.4, 8.0)
          ..lineTo(9.2, 13.6);
        canvas.drawPath(oct, stroke);
        canvas.drawLine(
          const Offset(2.5, 8.0),
          const Offset(13.5, 8.0),
          stroke,
        );
        canvas.drawPath(meridianLeft, stroke);
        canvas.drawPath(meridianRight, stroke);

      case BaoStepIconKind.failed:
        final oct = Path()
          ..moveTo(5.0, 2.2)
          ..lineTo(11.0, 2.2)
          ..lineTo(13.8, 5.0)
          ..lineTo(13.8, 11.0)
          ..lineTo(11.0, 13.8)
          ..lineTo(5.0, 13.8)
          ..lineTo(2.2, 11.0)
          ..lineTo(2.2, 5.0)
          ..close();
        canvas.drawPath(oct, stroke);
        canvas.drawLine(
          const Offset(8.0, 5.2),
          const Offset(8.0, 8.8),
          stroke,
        );
        canvas.drawRect(const Rect.fromLTWH(7.3, 10.6, 1.4, 1.4), fill);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_BaoStepIconPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.color != color;
}

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../theme/workbench_theme.dart' show themeColors;
import '../chat_models.dart';

/// BaoCode 专属步骤图标：细线结合阶梯轮廓，呼应品牌包子和字标。
enum BaoStepIconKind {
  /// 连续步骤折叠父图标（品牌包子）。
  foldSteps,

  /// 普通终端命令（终端框 + `>_`）。
  command,

  /// 后台终端命令（窗口右上角缺一格，亮一个运行块）。
  backgroundCommand,

  /// 读取文件（折角页 + 两行字）。
  read,

  /// 搜索与内容匹配（放大镜）。
  search,

  /// 列出目录（退阶页签文件夹）。
  listDir,

  /// 技能与通用内置工具（三个像素方格 + 一颗像素菱形）。
  skill,

  /// MCP 与外部连接（插头）。
  mcp,

  /// 网页与浏览器操作（地球）。
  web,

  /// 错误（切角框 + 感叹号）。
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

/// 渲染单枚 BaoCode 步骤图标。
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

/// 使用 16×16 设计坐标绘制细线图标，并随组件尺寸等比缩放。
class _BaoStepIconPainter extends CustomPainter {
  const _BaoStepIconPainter({required this.kind, required this.color});

  final BaoStepIconKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 16, size.height / 16);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    final fill = Paint()..color = color;

    // 和对照稿共用 16 格坐标，保留包子轮廓与清晰的操作符号。
    switch (kind) {
      case BaoStepIconKind.foldSteps:
        final bun = Path()
          ..moveTo(4, 3.4)
          ..lineTo(12, 3.4)
          ..lineTo(12, 4.8)
          ..lineTo(13.7, 4.8)
          ..lineTo(13.7, 6.5)
          ..lineTo(14.5, 6.5)
          ..lineTo(14.5, 12.1)
          ..lineTo(1.5, 12.1)
          ..lineTo(1.5, 6.5)
          ..lineTo(2.3, 6.5)
          ..lineTo(2.3, 4.8)
          ..lineTo(4, 4.8)
          ..close();
        canvas.drawPath(bun, stroke);
        canvas.drawRect(const Rect.fromLTWH(5.2, 7.6, .7, .7), fill);
        canvas.drawRect(const Rect.fromLTWH(10.1, 7.6, .7, .7), fill);

      case BaoStepIconKind.command:
      case BaoStepIconKind.backgroundCommand:
        if (kind == BaoStepIconKind.command) {
          canvas.drawRect(const Rect.fromLTWH(2.1, 3.2, 11.8, 9.6), stroke);
        } else {
          final frame = Path()
            ..moveTo(9.5, 3.2)
            ..lineTo(2.1, 3.2)
            ..lineTo(2.1, 12.8)
            ..lineTo(13.9, 12.8)
            ..lineTo(13.9, 7);
          canvas.drawPath(frame, stroke);
          canvas.drawRect(const Rect.fromLTWH(11.4, 2.3, 2.2, 2.2), fill);
        }
        final prompt = Path()
          ..moveTo(4.3, 6)
          ..lineTo(6.3, 7.7)
          ..lineTo(4.3, 9.4)
          ..moveTo(8.1, 9.5)
          ..lineTo(11.4, 9.5);
        canvas.drawPath(prompt, stroke);

      case BaoStepIconKind.read:
        final page = Path()
          ..moveTo(3.3, 1.9)
          ..lineTo(9.5, 1.9)
          ..lineTo(12.7, 5.1)
          ..lineTo(12.7, 14.1)
          ..lineTo(3.3, 14.1)
          ..close()
          ..moveTo(9.4, 2.2)
          ..lineTo(9.4, 5.2)
          ..lineTo(12.4, 5.2)
          ..moveTo(5.4, 8)
          ..lineTo(10.5, 8)
          ..moveTo(5.4, 10.5)
          ..lineTo(9.4, 10.5);
        canvas.drawPath(page, stroke);

      case BaoStepIconKind.search:
        canvas.drawCircle(const Offset(7, 7), 4.3, stroke);
        canvas.drawLine(
          const Offset(10.2, 10.2),
          const Offset(13.5, 13.5),
          stroke,
        );

      case BaoStepIconKind.listDir:
        final folder = Path()
          ..moveTo(1.9, 4)
          ..lineTo(5.9, 4)
          ..lineTo(7.2, 5.5)
          ..lineTo(14.1, 5.5)
          ..lineTo(14.1, 12.7)
          ..lineTo(1.9, 12.7)
          ..close()
          ..moveTo(2, 7)
          ..lineTo(14, 7);
        canvas.drawPath(folder, stroke);

      case BaoStepIconKind.skill:
        canvas.drawRect(const Rect.fromLTWH(2.1, 2.4, 4, 4), stroke);
        canvas.drawRect(const Rect.fromLTWH(2.1, 9.6, 4, 4), stroke);
        canvas.drawRect(const Rect.fromLTWH(9.7, 9.6, 4, 4), stroke);
        final sparkle = Path()
          ..moveTo(11.7, 2.1)
          ..lineTo(11.7, 3.2)
          ..moveTo(11.7, 5.4)
          ..lineTo(11.7, 6.5)
          ..moveTo(9.5, 4.3)
          ..lineTo(10.6, 4.3)
          ..moveTo(12.8, 4.3)
          ..lineTo(13.9, 4.3)
          ..moveTo(10.6, 4.3)
          ..lineTo(11.7, 3.2)
          ..lineTo(12.8, 4.3)
          ..lineTo(11.7, 5.4)
          ..close();
        canvas.drawPath(sparkle, stroke);

      case BaoStepIconKind.mcp:
        final plug = Path()
          ..moveTo(5.1, 2)
          ..lineTo(5.1, 5)
          ..moveTo(10.9, 2)
          ..lineTo(10.9, 5)
          ..moveTo(3.8, 5)
          ..lineTo(12.2, 5)
          ..lineTo(12.2, 7.7)
          ..cubicTo(12.2, 9.8, 10.6, 11.3, 8, 11.3)
          ..cubicTo(5.4, 11.3, 3.8, 9.8, 3.8, 7.7)
          ..close()
          ..moveTo(8, 11.3)
          ..lineTo(8, 14);
        canvas.drawPath(plug, stroke);

      case BaoStepIconKind.web:
        canvas.drawCircle(const Offset(8, 8), 6, stroke);
        final meridians = Path()
          ..moveTo(2.4, 8)
          ..lineTo(13.6, 8)
          ..moveTo(8, 2)
          ..cubicTo(5.2, 4.2, 5.2, 11.8, 8, 14)
          ..moveTo(8, 2)
          ..cubicTo(10.8, 4.2, 10.8, 11.8, 8, 14);
        canvas.drawPath(meridians, stroke);

      case BaoStepIconKind.failed:
        final alert = Path()
          ..moveTo(5, 2.1)
          ..lineTo(11, 2.1)
          ..lineTo(13.9, 5)
          ..lineTo(13.9, 11)
          ..lineTo(11, 13.9)
          ..lineTo(5, 13.9)
          ..lineTo(2.1, 11)
          ..lineTo(2.1, 5)
          ..close()
          ..moveTo(8, 4.9)
          ..lineTo(8, 9.1)
          ..moveTo(8, 11.2)
          ..lineTo(8, 11.6);
        canvas.drawPath(alert, stroke);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BaoStepIconPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.color != color;
}

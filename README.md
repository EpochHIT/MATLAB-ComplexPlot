# Complex Visualizer (MATLAB)

批量可视化复变函数的多种经典图像：
- 网格映射图：z 平面规则网格经 \( w=f(z) \) 的像；
- 相位肖像（Phase Portrait）：以相位为色相、幅值对数为亮度并叠加等模条纹。
 - 颜色追踪：保留点色在映射后的对应，配合“矩形同心辅助线”更直观。
 - 导数/积分分析：数值微分与路径积分的对比可视化。

## 目录结构

- `plot_mapping.m`：绘制 z 平面网格及其在 w 平面的映射（并排）。
- `phase_portrait.m`：生成相位肖像图（HSV 映射）。
- `batch_generate.m`：一键批量导出（mapping/color/derivative/integral/phase）。
- `plots/`：输出图片目录。

## 快速开始

1. 在 MATLAB 中将当前文件夹切换到本目录 `complex-visualizer`。
2. 运行脚本：

```matlab
% 交互式综合工具
comprehensive_function_explorer

% 一键批量导出（示例：网格映射）
batch_generate('mapping')
```

运行完成后，PNG 图片将保存在 `plots` 目录下，文件名形如：
- `map_sqrt.png`：sqrt 的网格映射结果；
- `phase_sqrt.png`：sqrt 的相位肖像结果。

## 自定义与美化

- 网格映射：
  - 直接调用 `plot_mapping(@(z) z.^2, [-2,2], [-2,2], 'NumLines', 14, 'Samples', 600)`。
  - 重要参数：
    - `NumLines`（网格线数）、`Samples`（每线采样点数）、`JumpFactor`（按相邻差分自适应的断裂阈值）、`EqualAxis`（等比例坐标）、`ShowContours`（是否在z平面显示等高线）。
    - 新增：`RectHelpers`（w/z 平面叠加矩形同心辅助线）、`RectCount`、`RectColor`、`RectLW`。

- 相位肖像：
  - 直接调用：`phase_portrait(@(z) exp(z), [-3,3], [-3,3], 'Resolution', 1200, 'StripeLevel', 0.2)`。
  - 重要参数：
    - `Resolution`（分辨率，标量或 `[nx ny]`）、`Gamma`（亮度伽马）、`Clip`（对数幅值裁剪范围）、`StripeLevel`（等模条纹强度）。

## 覆盖的函数

现在每个函数会生成三栏图像：
1. **左栏**：z 平面的网格 + 函数等高线（蓝色虚线=模长，红色点线=相位）
2. **中栏**：z 平面的相位肖像（直观看函数在输入域的行为）  
3. **右栏**：w 平面的网格映射（看变换后的几何形状）

函数列表：

- 恒等、幂函数（z^2, z^3, z^(1/2), z^(1/3)）、有理（1/z）、指数/对数（exp, log）、
- 三角（sin, cos, tan）、反三角（asin, acos, atan）、
- 双曲（sinh, cosh, tanh）、反双曲（asinh, acosh, atanh）。

> 注：存在奇点或分支切割的函数（如 1/z, log, sqrt, tan 等）在映射图中会自动分段；
> 相位肖像对 NaN/Inf 区域以白色标出。

## 兼容性与提示

- 代码在较新版本的 MATLAB 上开发，若遇到 `exportgraphics` 不可用，会自动降级使用 `print`。
- 若函数句柄不支持数组输入，内部会退化为逐点 `arrayfun` 求值。
- Windows 中文路径已测试，输出目录会自动创建。
- 已统一字体与线宽风格（viz_utils.m），导出默认 300 DPI。

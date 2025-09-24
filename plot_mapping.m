function hFig = plot_mapping(fhandle, xrange, yrange, varargin)
% plot_mapping  在 z 平面绘制规则网格及其在 w=f(z) 下的像（并排显示）
%
%   hFig = plot_mapping(@(z) z.^2, [-2, 2], [-2, 2], 'NumLines', 12, ...)
%
% 参数（Name-Value）：
%   'NumLines'   : 每个方向的网格线条数（包含边界），默认 12
%   'Samples'    : 每条网格线的采样点数，默认 400
%   'ZColor'     : z 平面网格颜色，默认 [0.6 0.6 0.6]
%   'WColor'     : w 平面网格颜色，默认 [0 0.447 0.741]
%   'LineWidth'  : 线宽，默认 1.0
%   'Title'      : 图标题前缀（会分别加 "z-plane" 与 "w-plane"），默认空
%   'SavePath'   : 若非空，保存为 PNG 到该路径
%   'ShowAxes'   : 是否显示坐标轴，默认 true
%   'EqualAxis'  : 是否等比例坐标，默认 true
%   'JumpFactor' : 在 w 平面中以相邻差分的中位数为尺度的断裂阈值，默认 12
%   'ShowContours' : 是否在 z 平面显示函数等高线，默认 true
%   'RectHelpers'  : 是否叠加矩形同心辅助线（z 与 w 平面），默认 false
%   'RectCount'    : 矩形圈数，默认 8
%   'RectColor'    : 矩形辅助线颜色，默认 [0.15 0.15 0.15]
%   'RectLW'       : 矩形线宽，默认 1.0
%
% 返回：
%   hFig : figure 句柄
%
% 说明：
%   - 会对 NaN/Inf 自动断开折线，避免跨越奇点；
%   - 还会依据相邻点在 w 平面的“异常跳变”做分段，改善分支切割显示。

% 解析输入参数
ip = inputParser;
ip.addRequired('fhandle', @(f) isa(f, 'function_handle'));
ip.addRequired('xrange', @(v) isnumeric(v) && numel(v)==2);
ip.addRequired('yrange', @(v) isnumeric(v) && numel(v)==2);
ip.addParameter('NumLines', 12, @(v) isnumeric(v) && isscalar(v) && v>=2);
ip.addParameter('Samples', 400, @(v) isnumeric(v) && isscalar(v) && v>=10);
ip.addParameter('ZColor', [0.6 0.6 0.6], @(v) isnumeric(v) && numel(v)==3);
ip.addParameter('WColor', [0 0.4470 0.7410], @(v) isnumeric(v) && numel(v)==3);
ip.addParameter('LineWidth', 1.0, @(v) isnumeric(v) && isscalar(v) && v>0);
ip.addParameter('Title', '', @(v) ischar(v) || isstring(v));
ip.addParameter('SavePath', '', @(v) ischar(v) || isstring(v));
ip.addParameter('ShowAxes', true, @(v) islogical(v) && isscalar(v));
ip.addParameter('EqualAxis', true, @(v) islogical(v) && isscalar(v));
ip.addParameter('JumpFactor', 12, @(v) isnumeric(v) && isscalar(v) && v>0);
ip.addParameter('ShowContours', true, @(v) islogical(v) && isscalar(v));
ip.addParameter('RectHelpers', false, @(v) islogical(v) && isscalar(v));
ip.addParameter('RectCount', 8, @(v) isnumeric(v) && isscalar(v) && v>=2);
ip.addParameter('RectColor', [0.15 0.15 0.15], @(v) isnumeric(v) && numel(v)==3);
ip.addParameter('RectLW', 1.0, @(v) isnumeric(v) && isscalar(v) && v>0);
ip.parse(fhandle, xrange, yrange, varargin{:});
P = ip.Results;

% 坐标范围与采样
xmin = xrange(1); xmax = xrange(2);
ymin = yrange(1); ymax = yrange(2);
nx = max(2, round(P.NumLines));
ny = max(2, round(P.NumLines));
ns = max(10, round(P.Samples));

% 构造等距线位置与参数化采样
xLines = linspace(xmin, xmax, nx);
yLines = linspace(ymin, ymax, ny);
px = linspace(xmin, xmax, ns);
py = linspace(ymin, ymax, ns);

% 创建图窗与子图
hFig = figure('Color', 'w');
try, viz_utils('figure', hFig); end
try
    tiledlayout(hFig, 1, 3, 'Padding', 'compact', 'TileSpacing', 'compact');
catch
    % 兼容旧版本
    subplot(1, 3, 1);
end

% 左：z 平面网格 + 函数等高线
if exist('tiledlayout', 'file')
    nexttile; 
else
    subplot(1, 3, 1);
end
hold on; box on;
% 纵线 x = const
for i = 1:numel(xLines)
    x0 = xLines(i);
    z = x0 + 1i*py;
    plot(real(z), imag(z), 'Color', P.ZColor, 'LineWidth', P.LineWidth);
end
% 横线 y = const
for j = 1:numel(yLines)
    y0 = yLines(j);
    z = px + 1i*y0;
    plot(real(z), imag(z), 'Color', P.ZColor, 'LineWidth', P.LineWidth);
end

% 叠加函数在 z 平面的等高线图
if P.ShowContours
    [ZZ_X, ZZ_Y] = meshgrid(linspace(xmin, xmax, 150), linspace(ymin, ymax, 150));
    ZZ = ZZ_X + 1i*ZZ_Y;
    WW = safe_eval(P.fhandle, ZZ);
    RR = abs(WW);
    AA = angle(WW);

    % 绘制模长等高线（淡蓝色）
    if any(isfinite(RR(:)))
        contour(ZZ_X, ZZ_Y, RR, 8, 'Color', [0.3 0.6 0.9], 'LineWidth', 0.8, 'LineStyle', '--');
    end
    % 绘制相位等高线（淡红色）
    if any(isfinite(AA(:)))
        contour(ZZ_X, ZZ_Y, AA, 8, 'Color', [0.9 0.3 0.3], 'LineWidth', 0.8, 'LineStyle', ':');
    end
end
if P.ShowAxes
    plot([xmin xmax], [0 0], 'k-', 'LineWidth', 0.5);
    plot([0 0], [ymin ymax], 'k-', 'LineWidth', 0.5);
end
% 叠加矩形同心辅助线（z 平面）
if P.RectHelpers
    rects = build_rect_helpers([xmin xmax], [ymin ymax], P.RectCount);
    for r=1:numel(rects)
        z = rects{r};
        plot(real(z), imag(z), '-', 'Color', P.RectColor, 'LineWidth', P.RectLW);
    end
end
axis tight; if P.EqualAxis, axis equal; end
xlim([xmin xmax]); ylim([ymin ymax]);
title(strtrim(sprintf('%s %s', P.Title, 'z-plane (grid + contours)')));
xlabel('Re(z)'); ylabel('Im(z)');
try, viz_utils('style', gca); end

% 中：z 平面的相位肖像（缩略版）
if exist('tiledlayout', 'file')
    nexttile; 
else
    subplot(1, 3, 2);
end
[zx_fine, zy_fine] = meshgrid(linspace(xmin, xmax, 200), linspace(ymin, ymax, 200));
z_fine = zx_fine + 1i*zy_fine;
w_fine = safe_eval(P.fhandle, z_fine);
h_fine = mod((angle(w_fine) + pi)/(2*pi), 1);
r_fine = abs(w_fine);
l_fine = log10(r_fine + eps);
v_fine = l_fine; v_fine = (v_fine - min(v_fine(:))) / (max(v_fine(:)) - min(v_fine(:)) + eps);
v_fine = min(max(v_fine, 0), 1);
hsv_fine = cat(3, h_fine, 0.8*ones(size(h_fine)), v_fine.^0.8);
rgb_fine = hsv2rgb(hsv_fine);
mask_fine = ~isfinite(w_fine);
if any(mask_fine(:))
    for c = 1:3
        ch = rgb_fine(:,:,c);
        ch(mask_fine) = 1;
        rgb_fine(:,:,c) = ch;
    end
end
image(linspace(xmin, xmax, size(rgb_fine,2)), linspace(ymin, ymax, size(rgb_fine,1)), rgb_fine);
axis image; set(gca,'YDir','normal'); box on;
title(strtrim(sprintf('%s %s', P.Title, 'phase in z-plane')));
xlabel('Re(z)'); ylabel('Im(z)');
try, viz_utils('style', gca); end

% 右：w 平面网格（映射）
if exist('tiledlayout', 'file')
    axW = nexttile; 
else
    axW = subplot(1, 3, 3);
end
hold(axW, 'on'); box(axW, 'on');
% 纵线映射：x = const
for i = 1:numel(xLines)
    x0 = xLines(i);
    z = x0 + 1i*py;
    w = safe_eval(P.fhandle, z);
    plot_segmented(axW, w, P.WColor, P.LineWidth, P.JumpFactor);
end
% 横线映射：y = const
for j = 1:numel(yLines)
    y0 = yLines(j);
    z = px + 1i*y0;
    w = safe_eval(P.fhandle, z);
    plot_segmented(axW, w, P.WColor, P.LineWidth, P.JumpFactor);
end
if P.ShowAxes
    % 自动根据已绘点范围画坐标轴
    xl = xlim(axW); yl = ylim(axW);
    plot(axW, xl, [0 0], 'k-', 'LineWidth', 0.5);
    plot(axW, [0 0], yl, 'k-', 'LineWidth', 0.5);
end
% 映射矩形辅助线到 w 平面
if P.RectHelpers
    if ~exist('rects','var')
        rects = build_rect_helpers([xmin xmax], [ymin ymax], P.RectCount);
    end
    for r=1:numel(rects)
        z = rects{r};
        w = safe_eval(P.fhandle, z);
        plot_segmented(axW, w, P.RectColor, P.RectLW, P.JumpFactor);
    end
end
axis(axW, 'tight'); if P.EqualAxis, axis(axW, 'equal'); end
title(axW, strtrim(sprintf('%s %s', P.Title, 'w = f(z)')));
xlabel(axW, 'Re(w)'); ylabel(axW, 'Im(w)');
try, viz_utils('style', axW); end

% 保存
if ~isempty(P.SavePath)
    try
        viz_utils('export', hFig, P.SavePath);
    catch
        save_png(hFig, P.SavePath);
    end
end

end

% --- 内部函数：安全求值，防止错误中断 ---
function w = safe_eval(f, z)
try
    w = f(z);
catch
    % 若函数不支持向量化，尝试逐点
    w = arrayfun(@(zz) safe_scalar(f, zz), z);
end
% 将极端值限制一下，避免溢出影响可视化
mask = ~isfinite(w);
w(mask) = NaN;
end

% --- 构造矩形同心辅助线 ---
function rects = build_rect_helpers(xr, yr, k)
rects = {};
t = linspace(0.05, 0.9, max(2, round(k)));
for i=1:numel(t)
    a = t(i);
    [xr2, yr2] = shrink_box(xr, yr, a);
    rects{end+1} = rectangle_path(xr2, yr2, 400); %#ok<AGROW>
end
end

function [xr2, yr2] = shrink_box(xr, yr, a)
cx = mean(xr); cy = mean(yr);
hw = diff(xr)/2; hh = diff(yr)/2;
hw2 = (1-a)*hw; hh2 = (1-a)*hh;
xr2 = [cx-hw2, cx+hw2];
yr2 = [cy-hh2, cy+hh2];
end

function z = rectangle_path(xr, yr, n)
if nargin<3, n = 200; end
n = max(40, round(n));
nq = max(10, floor(n/4));
x1 = linspace(xr(1), xr(2), nq);
y1 = yr(1) * ones(1, nq);
x2 = xr(2) * ones(1, nq);
y2 = linspace(yr(1), yr(2), nq);
x3 = linspace(xr(2), xr(1), nq);
y3 = yr(2) * ones(1, nq);
x4 = xr(1) * ones(1, nq);
y4 = linspace(yr(2), yr(1), nq);
x = [x1(1:end-1), x2(1:end-1), x3(1:end-1), x4];
y = [y1(1:end-1), y2(1:end-1), y3(1:end-1), y4];
z = x + 1i*y;
end

function w = safe_scalar(f, z)
try
    w = f(z);
    if ~isfinite(w), w = NaN; end
catch
    w = NaN;
end
end

% --- 内部函数：分段绘制复值折线（处理 NaN/Inf 与跳变） ---
function plot_segmented(ax, w, color, lw, jumpFactor)
% 基于相邻差分的鲁棒阈值拆分
finiteMask = isfinite(w);
idx = 1:numel(w);
groups = split_groups(finiteMask);
for k = 1:numel(groups)
    g = groups{k};
    if numel(g) < 2, continue; end
    ww = w(g);
    % 跳变阈值
    d = abs(diff(ww));
    d = d(isfinite(d));
    if isempty(d)
        thr = Inf;
    else
        medd = median(d);
        if medd <= 0
            thr = Inf;
        else
            thr = jumpFactor * medd;
        end
    end
    % 按阈值进一步分段
    cuts = find(abs(diff(ww)) > thr);
    if isempty(cuts)
        plot(ax, real(ww), imag(ww), '-', 'Color', color, 'LineWidth', lw);
    else
        s = 1;
        for c = [cuts(:).', numel(ww)-1]
            e = c;
            seg = ww(s:e);
            if numel(seg) >= 2
                plot(ax, real(seg), imag(seg), '-', 'Color', color, 'LineWidth', lw);
            end
            s = c+1;
        end
        % 尾段
        if s <= numel(ww)
            seg = ww(s:end);
            if numel(seg) >= 2
                plot(ax, real(seg), imag(seg), '-', 'Color', color, 'LineWidth', lw);
            end
        end
    end
end
end

% --- 将逻辑向量中连续 true 的索引分组 ---
function groups = split_groups(mask)
groups = {};
if ~any(mask), return; end
dm = diff([false; mask(:); false]);
starts = find(dm==1);
ends   = find(dm==-1)-1;
for i = 1:numel(starts)
    groups{end+1} = starts(i):ends(i); %#ok<AGROW>
end
end

% --- 保存 PNG（优先用 exportgraphics） ---
function save_png(fig, path)
[folder, ~, ~] = fileparts(char(path));
if ~isempty(folder) && exist(folder, 'dir')==0
    mkdir(folder);
end
try
    exportgraphics(fig, path, 'Resolution', 200);
catch
    % 兼容旧版 MATLAB
    set(fig, 'PaperPositionMode','auto');
    print(fig, path, '-dpng', '-r200');
end
end

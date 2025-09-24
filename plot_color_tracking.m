function hFig = plot_color_tracking(fhandle, xrange, yrange, varargin)
% plot_color_tracking  颜色追踪的复函数映射可视化
%
%   hFig = plot_color_tracking(@(z) z.^2, [-2, 2], [-2, 2])
%
% 为 z 平面的每个点分配颜色，在 w=f(z) 映射后保持相同颜色，便于追踪点的去向。
%
% Name-Value 参数：
%   'GridRes'     : 网格分辨率 [nx ny] 或标量，默认 [50 50]
%   'ColorMode'   : 颜色分配模式：'position'(基于位置) 或 'checker'(棋盘)，默认 'position'
%   'MarkerSize'  : 点的大小，默认 15
%   'Title'       : 图标题前缀，默认空
%   'SavePath'    : 保存路径，默认空
%   'ShowAxes'    : 是否显示坐标轴，默认 true
%   'EqualAxis'   : 是否等比例坐标，默认 true
%   'LineStyle'   : 辅助线类型：'cartesian'|'polar'|'rect'|'none'（自动依据函数推荐在外部传入），默认 'cartesian'
%   'HelperDensity': 辅助线密度（标量或 [radial angular] / [nx ny]），默认 8
%   'HelperLineWidth': 辅助线宽度，默认 1.0
%   'JumpFactor'  : 分段绘制的跳变阈值因子，默认 12（基于中位数差分）

ip = inputParser;
ip.addRequired('fhandle', @(f) isa(f, 'function_handle'));
ip.addRequired('xrange', @(v) isnumeric(v) && numel(v)==2);
ip.addRequired('yrange', @(v) isnumeric(v) && numel(v)==2);
ip.addParameter('GridRes', [50 50], @(v) isnumeric(v) && (isscalar(v) || (isvector(v)&&numel(v)==2)));
ip.addParameter('ColorMode', 'position', @(v) ismember(v, {'position', 'checker'}));
ip.addParameter('MarkerSize', 15, @(v) isnumeric(v) && isscalar(v) && v>0);
ip.addParameter('Title', '', @(v) ischar(v) || isstring(v));
ip.addParameter('SavePath', '', @(v) ischar(v) || isstring(v));
ip.addParameter('ShowAxes', true, @(v) islogical(v) && isscalar(v));
ip.addParameter('EqualAxis', true, @(v) islogical(v) && isscalar(v));
ip.addParameter('LineStyle', 'cartesian', @(v) ismember(v, {'cartesian', 'polar', 'rect', 'none'}));
ip.addParameter('HelperDensity', 8, @(v) isnumeric(v) && (isscalar(v) || (isvector(v)&&numel(v)==2)));
ip.addParameter('HelperLineWidth', 1.0, @(v) isnumeric(v) && isscalar(v) && v>0);
ip.addParameter('JumpFactor', 12, @(v) isnumeric(v) && isscalar(v) && v>0);
ip.parse(fhandle, xrange, yrange, varargin{:});
P = ip.Results;

% 网格分辨率
if isscalar(P.GridRes)
    nx = P.GridRes; ny = P.GridRes;
else
    nx = P.GridRes(1); ny = P.GridRes(2);
end

% 创建网格
x = linspace(xrange(1), xrange(2), nx);
y = linspace(yrange(1), yrange(2), ny);
[X, Y] = meshgrid(x, y);
Z = X + 1i*Y;

% 计算映射
W = safe_eval(P.fhandle, Z);

% 生成颜色
switch P.ColorMode
    case 'position'
        % 基于位置的颜色编码
        H = mod((angle(Z) + pi)/(2*pi), 1);  % 用原位置的相位作色相
        S = 0.8 * ones(size(Z));             % 固定饱和度
        V = 0.3 + 0.7 * (abs(Z) - min(abs(Z(:)))) / (max(abs(Z(:))) - min(abs(Z(:))) + eps); % 用原位置的模长作亮度
        Colors = hsv2rgb(cat(3, H, S, V));
    case 'checker'
        % 棋盘模式
        checker = mod(floor(X*4) + floor(Y*4), 2);
        Colors = zeros(size(X,1), size(X,2), 3);
        Colors(:,:,1) = checker * 0.8 + 0.2;      % 红色通道
        Colors(:,:,2) = (1-checker) * 0.8 + 0.2;  % 绿色通道
        Colors(:,:,3) = 0.5;                       % 蓝色通道固定
end

% 创建图形
hFig = figure('Color', 'w', 'Position', [100 100 1200 520]);
try, viz_utils('figure', hFig); end

% 左图：z 平面的彩色网格
subplot(1, 2, 1);
hold on;
try
    scatter(real(Z(:)), imag(Z(:)), P.MarkerSize, reshape(Colors, [], 3), 'filled', ...
        'MarkerEdgeColor','none', 'MarkerFaceAlpha',0.95);
catch
    scatter(real(Z(:)), imag(Z(:)), P.MarkerSize, reshape(Colors, [], 3), 'filled');
end

% 添加辅助线（z 平面）
curves = generate_helper_curves(P.LineStyle, xrange, yrange, P.HelperDensity);
for k = 1:numel(curves)
    cz = curves(k).z;
    plot(real(cz), imag(cz), curves(k).style, 'Color', curves(k).color, 'LineWidth', P.HelperLineWidth);
end

if P.ShowAxes
    plot(xrange, [0 0], 'k-', 'LineWidth', 0.5);
    plot([0 0], yrange, 'k-', 'LineWidth', 0.5);
end
if P.EqualAxis, axis equal; end
try, viz_utils('style', gca); end
xlim(xrange); ylim(yrange);
title(sprintf('%s z-plane (colored grid)', P.Title));
xlabel('Re(z)'); ylabel('Im(z)');

% 右图：w 平面的映射（保持相同颜色）
subplot(1, 2, 2);
hold on;
finite_mask = isfinite(W);
if any(finite_mask(:))
    W_finite = W(finite_mask);
    Colors_finite = reshape(Colors, [], 3);
    Colors_finite = Colors_finite(finite_mask(:), :);
    
    scatter(real(W_finite), imag(W_finite), P.MarkerSize, Colors_finite, 'filled');
    
    % 将 z 平面的辅助线映射到 w 平面
    for k = 1:numel(curves)
        cz = curves(k).z;
        cw = safe_eval(P.fhandle, cz);
        plot_segmented_complex(gca, cw, curves(k).color, P.HelperLineWidth, P.JumpFactor);
    end
    
    if P.ShowAxes
        xl = xlim; yl = ylim;
        plot(xl, [0 0], 'k-', 'LineWidth', 0.5);
        plot([0 0], yl, 'k-', 'LineWidth', 0.5);
    end
end
if P.EqualAxis, axis equal; end
try, viz_utils('style', gca); end
title(sprintf('%s w = f(z) (color tracking)', P.Title));
xlabel('Re(w)'); ylabel('Im(w)');

% 保存
if ~isempty(P.SavePath)
    try
        viz_utils('export', hFig, P.SavePath);
    catch
        save_png(hFig, P.SavePath);
    end
end

end

function w = safe_eval(f, z)
try
    w = f(z);
catch
    w = arrayfun(@(zz) safe_scalar(f, zz), z);
end
end

function w = safe_scalar(f, z)
try
    w = f(z);
    if ~isfinite(w), w = NaN; end
catch
    w = NaN;
end
end

function save_png(fig, path)
[folder, ~, ~] = fileparts(char(path));
if ~isempty(folder) && exist(folder, 'dir')==0
    mkdir(folder);
end
try
    exportgraphics(fig, path, 'Resolution', 200);
catch
    set(fig, 'PaperPositionMode','auto');
    print(fig, path, '-dpng', '-r200');
end
end

function curves = generate_helper_curves(style, xrange, yrange, density)
% 生成用于 z 平面的辅助曲线集合
% 返回数组，每个元素包含：z(1xn 复向量), color(1x3), style(':' 或 '-.')

if isscalar(density)
    d1 = density; d2 = density;
else
    d1 = density(1); d2 = density(2);
end
d1 = max(3, round(d1)); d2 = max(6, round(d2));

curves = struct('z', {}, 'color', {}, 'style', {});

switch style
    case 'cartesian'
        % 竖线 x=const
        xs = linspace(xrange(1), xrange(2), d1);
        py = linspace(yrange(1), yrange(2), 400);
        for i=1:numel(xs)
            z = xs(i) + 1i*py;
            curves(end+1) = struct('z', z, 'color', [0.2 0.2 0.2], 'style', ':'); %#ok<AGROW>
        end
        % 横线 y=const
        ys = linspace(yrange(1), yrange(2), d2);
        px = linspace(xrange(1), xrange(2), 400);
        for j=1:numel(ys)
            z = px + 1i*ys(j);
            curves(end+1) = struct('z', z, 'color', [0.2 0.2 0.2], 'style', ':'); %#ok<AGROW>
        end
    case 'polar'
        cx = mean(xrange); cy = mean(yrange);
        c = cx + 1i*cy;
        maxr = max([abs(xrange - cx), abs(yrange - cy)]);
        % 同心圆
        rs = linspace(0.15*maxr, 0.95*maxr, d1);
        th = linspace(0, 2*pi, 600);
        for r = rs
            z = c + r * exp(1i*th);
            curves(end+1) = struct('z', z, 'color', [0.25 0.25 0.25], 'style', ':'); %#ok<AGROW>
        end
        % 射线
        thetas = linspace(0, 2*pi, d2+1); thetas(end) = [];
        for t = thetas
            z = c + linspace(0, maxr, 400) .* exp(1i*t);
            curves(end+1) = struct('z', z, 'color', [0.25 0.25 0.25], 'style', ':'); %#ok<AGROW>
        end
    case 'rect'
        % 矩形同心环（实线）
        nx = max(4, round(d1));
        t = linspace(0.05, 0.9, nx); % 从外向内均匀收缩
        for k = 1:numel(t)
            alpha = t(k);
            [xr2, yr2] = shrink_box(xrange, yrange, alpha);
            z = rectangle_path(xr2, yr2, 400);
            curves(end+1) = struct('z', z, 'color', [0.15 0.15 0.15], 'style', '-'); %#ok<AGROW>
        end
    otherwise
        % 不添加辅助线
end
end

function [xr2, yr2] = shrink_box(xr, yr, a)
% 以中心为基准按比例 a 收缩框（a∈[0,1)）。a=0 表示原框，a→1 表示缩至中心。
cx = mean(xr); cy = mean(yr);
hw = diff(xr)/2; hh = diff(yr)/2;
hw2 = (1-a) * hw; hh2 = (1-a) * hh;
xr2 = [cx - hw2, cx + hw2];
yr2 = [cy - hh2, cy + hh2];
end

function z = rectangle_path(xr, yr, n)
% 生成矩形闭合折线（复向量），按四边均匀采样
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

function plot_segmented_complex(ax, w, color, lw, jumpFactor)
% 分段绘制复曲线，处理 NaN/Inf 和异常跳变
mask = isfinite(w);
if ~any(mask), return; end
idx = 1:numel(w);
groups = split_groups(mask);
for k=1:numel(groups)
    g = groups{k};
    if numel(g) < 2, continue; end
    ww = w(g);
    dd = abs(diff(ww)); dd = dd(isfinite(dd));
    if isempty(dd)
        thr = Inf;
    else
        med = median(dd);
        thr = (med>0) * jumpFactor * med + (med==0)*Inf;
    end
    cuts = find(abs(diff(ww)) > thr);
    s = 1;
    if isempty(cuts)
        plot(ax, real(ww), imag(ww), 'Color', color, 'LineWidth', lw);
    else
        for c = [cuts(:).', numel(ww)-1]
            e = c;
            seg = ww(s:e);
            if numel(seg) >= 2
                plot(ax, real(seg), imag(seg), 'Color', color, 'LineWidth', lw);
            end
            s = c+1;
        end
        if s <= numel(ww)
            seg = ww(s:end);
            if numel(seg) >= 2
                plot(ax, real(seg), imag(seg), 'Color', color, 'LineWidth', lw);
            end
        end
    end
end
end

function groups = split_groups(mask)
groups = {};
dm = diff([false; mask(:); false]);
starts = find(dm==1); ends = find(dm==-1)-1;
for i=1:numel(starts)
    groups{end+1} = starts(i):ends(i); %#ok<AGROW>
end
end
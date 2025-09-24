function hFig = plot_derivative_analysis(fhandle, xrange, yrange, varargin)
% plot_derivative_analysis  复函数导数的可视化分析
%
%   hFig = plot_derivative_analysis(@(z) z.^2, [-2, 2], [-2, 2])
%
% 可视化复函数的导数 f'(z)，包括：
% - 导数的模长（局部放大率）
% - 导数的相位（局部旋转角）
% - 雅可比行列式（面积放大率）
%
% Name-Value 参数：
%   'Resolution'  : 网格分辨率，默认 [100 100]
%   'DeltaH'      : 数值微分步长，默认 1e-6
%   'Title'       : 图标题前缀，默认空
%   'SavePath'    : 保存路径，默认空
%   'ShowVectors' : 是否显示导数向量场，默认 false

ip = inputParser;
ip.addRequired('fhandle', @(f) isa(f, 'function_handle'));
ip.addRequired('xrange', @(v) isnumeric(v) && numel(v)==2);
ip.addRequired('yrange', @(v) isnumeric(v) && numel(v)==2);
ip.addParameter('Resolution', [100 100], @(v) isnumeric(v) && (isscalar(v) || (isvector(v)&&numel(v)==2)));
ip.addParameter('DeltaH', 1e-6, @(v) isnumeric(v) && isscalar(v) && v>0);
ip.addParameter('Title', '', @(v) ischar(v) || isstring(v));
ip.addParameter('SavePath', '', @(v) ischar(v) || isstring(v));
ip.addParameter('ShowVectors', false, @(v) islogical(v) && isscalar(v));
ip.parse(fhandle, xrange, yrange, varargin{:});
P = ip.Results;

% 网格设置
if isscalar(P.Resolution)
    nx = P.Resolution; ny = P.Resolution;
else
    nx = P.Resolution(1); ny = P.Resolution(2);
end

x = linspace(xrange(1), xrange(2), nx);
y = linspace(yrange(1), yrange(2), ny);
[X, Y] = meshgrid(x, y);
Z = X + 1i*Y;

% 计算导数（数值微分）
h = P.DeltaH;
dfdz = (safe_eval(P.fhandle, Z + h) - safe_eval(P.fhandle, Z - h)) / (2*h);

% 导数的模长和相位
deriv_mag = abs(dfdz);
deriv_phase = angle(dfdz);

% 雅可比行列式（面积放大率）
jacobian_det = deriv_mag.^2;

% 创建图形
hFig = figure('Color', 'w', 'Position', [100 100 1500 520]);
try, viz_utils('figure', hFig); end

% 第一子图：导数模长（局部放大率）
subplot(1, 3, 1);
finite_mask = isfinite(deriv_mag) & deriv_mag > 0;
if any(finite_mask(:))
    log_mag = log10(deriv_mag);
    log_mag(~finite_mask) = NaN;
    
    imagesc(x, y, log_mag); 
    colorbar; 
    set(gca, 'YDir', 'normal');
    title(sprintf('%s |f''(z)| (log scale)', P.Title));
    xlabel('Re(z)'); ylabel('Im(z)');
    try, viz_utils('style', gca); end
    
    % 添加等高线
    hold on;
    contour(X, Y, deriv_mag, 'k-', 'LineWidth', 0.5);
end

% 第二子图：导数相位（局部旋转角）
subplot(1, 3, 2);
phase_img = mod((deriv_phase + pi)/(2*pi), 1);
finite_mask = isfinite(deriv_phase);
if any(finite_mask(:))
    imagesc(x, y, phase_img);
    colormap(gca, hsv); colorbar;
    set(gca, 'YDir', 'normal');
    title(sprintf('%s arg(f''(z))', P.Title));
    xlabel('Re(z)'); ylabel('Im(z)');
    try, viz_utils('style', gca); end
    
    % 添加向量场
    if P.ShowVectors
        hold on;
        step = max(1, round(nx/20));
        [sub_X, sub_Y] = meshgrid(x(1:step:end), y(1:step:end));
        sub_Z = sub_X + 1i*sub_Y;
        sub_dF = (safe_eval(P.fhandle, sub_Z + h) - safe_eval(P.fhandle, sub_Z - h)) / (2*h);
        u = real(sub_dF);
        v = imag(sub_dF);
        quiver(sub_X, sub_Y, u, v, 0.5, 'w', 'LineWidth', 1);
    end
end

% 第三子图：雅可比行列式（面积放大率）
subplot(1, 3, 3);
finite_mask = isfinite(jacobian_det) & jacobian_det > 0;
if any(finite_mask(:))
    log_jac = log10(jacobian_det);
    log_jac(~finite_mask) = NaN;
    
    imagesc(x, y, log_jac);
    colorbar;
    set(gca, 'YDir', 'normal');
    title(sprintf('%s |f''(z)|^2 (area scaling)', P.Title));
    xlabel('Re(z)'); ylabel('Im(z)');
    try, viz_utils('style', gca); end
    
    % 标记特殊点
    hold on;
    % 零点（导数为0）
    zero_mask = abs(dfdz) < 1e-10;
    if any(zero_mask(:))
        [zy, zx] = find(zero_mask);
        plot(x(zx), y(zy), 'ro', 'MarkerSize', 8, 'LineWidth', 2);
    end
    
    % 极点（导数很大）
    pole_mask = abs(dfdz) > 1e6;
    if any(pole_mask(:))
        [py, px] = find(pole_mask);
        plot(x(px), y(py), 'r^', 'MarkerSize', 8, 'LineWidth', 2);
    end
end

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
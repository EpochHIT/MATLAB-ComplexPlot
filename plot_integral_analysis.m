function hFig = plot_integral_analysis(fhandle, start_point, end_point, varargin)
% plot_integral_analysis  复函数积分的可视化分析
%
%   hFig = plot_integral_analysis(@(z) z.^2, -1-1i, 1+1i)
%
% 可视化复函数的路径积分，包括：
% - 不同积分路径的比较
% - 积分值的计算和显示
% - 路径无关性的验证
%
% Name-Value 参数：
%   'Paths'       : 路径类型 {'direct', 'real_first', 'imag_first', 'circular'}，默认所有
%   'NumPoints'   : 每条路径的采样点数，默认 1000
%   'PlotDomain'  : 绘制域 [xmin xmax ymin ymax]，默认自动
%   'Title'       : 图标题前缀，默认空
%   'SavePath'    : 保存路径，默认空
%   'ShowField'   : 是否显示向量场，默认 true

ip = inputParser;
ip.addRequired('fhandle', @(f) isa(f, 'function_handle'));
ip.addRequired('start_point', @(v) isnumeric(v) && isscalar(v));
ip.addRequired('end_point', @(v) isnumeric(v) && isscalar(v));
ip.addParameter('Paths', {'direct', 'real_first', 'imag_first', 'circular'}, @(v) iscell(v));
ip.addParameter('NumPoints', 1000, @(v) isnumeric(v) && isscalar(v) && v>10);
ip.addParameter('PlotDomain', [], @(v) isempty(v) || (isnumeric(v) && numel(v)==4));
ip.addParameter('Title', '', @(v) ischar(v) || isstring(v));
ip.addParameter('SavePath', '', @(v) ischar(v) || isstring(v));
ip.addParameter('ShowField', true, @(v) islogical(v) && isscalar(v));
ip.parse(fhandle, start_point, end_point, varargin{:});
P = ip.Results;

z1 = P.start_point;
z2 = P.end_point;

% 确定绘图域
if isempty(P.PlotDomain)
    margin = max(abs(z2-z1), 1) * 0.5;
    center = (z1 + z2) / 2;
    xmin = real(center) - margin; xmax = real(center) + margin;
    ymin = imag(center) - margin; ymax = imag(center) + margin;
else
    xmin = P.PlotDomain(1); xmax = P.PlotDomain(2);
    ymin = P.PlotDomain(3); ymax = P.PlotDomain(4);
end

% 生成积分路径
paths = struct();
for i = 1:length(P.Paths)
    path_type = P.Paths{i};
    switch path_type
        case 'direct'
            t = linspace(0, 1, P.NumPoints);
            paths.direct = z1 + t * (z2 - z1);
            
        case 'real_first'
            t1 = linspace(0, 1, P.NumPoints/2);
            t2 = linspace(0, 1, P.NumPoints/2);
            path1 = z1 + t1 * (real(z2-z1));  % 先沿实轴
            path2 = real(z2) + 1i*real(z1) + 1i*t2 * imag(z2-z1);  % 再沿虚轴
            paths.real_first = [path1, path2];
            
        case 'imag_first'
            t1 = linspace(0, 1, P.NumPoints/2);
            t2 = linspace(0, 1, P.NumPoints/2);
            path1 = z1 + 1i*t1 * imag(z2-z1);  % 先沿虚轴
            path2 = real(z1) + 1i*real(z2) + t2 * real(z2-z1);  % 再沿实轴
            paths.imag_first = [path1, path2];
            
        case 'circular'
            center = (z1 + z2) / 2;
            radius = abs(z2 - z1) / 2;
            theta1 = angle(z1 - center);
            theta2 = angle(z2 - center);
            if theta2 < theta1, theta2 = theta2 + 2*pi; end
            theta = linspace(theta1, theta2, P.NumPoints);
            paths.circular = center + radius * exp(1i*theta);
    end
end

% 计算积分
integrals = struct();
path_names = fieldnames(paths);
for i = 1:length(path_names)
    name = path_names{i};
    path = paths.(name);
    integral_value = compute_path_integral(P.fhandle, path);
    integrals.(name) = integral_value;
end

% 创建图形
hFig = figure('Color', 'w', 'Position', [100 100 1200 820]);
try, viz_utils('figure', hFig); end

% 上图：路径比较和向量场
subplot(2, 1, 1);

% 绘制向量场（如果需要）
if P.ShowField
    [X, Y] = meshgrid(linspace(xmin, xmax, 20), linspace(ymin, ymax, 20));
    Z = X + 1i*Y;
    F = safe_eval(P.fhandle, Z);
    U = real(F); V = imag(F);
    finite_mask = isfinite(U) & isfinite(V);
    if any(finite_mask(:))
        quiver(X(finite_mask), Y(finite_mask), U(finite_mask), V(finite_mask), 0.5, ...
            'Color', [0.7 0.7 0.7], 'LineWidth', 0.8);
    end
    hold on;
end

% 绘制积分路径
colors = {'r-', 'b-', 'g-', 'm-'};
legend_entries = {};
for i = 1:length(path_names)
    name = path_names{i};
    path = paths.(name);
    plot(real(path), imag(path), colors{mod(i-1,4)+1}, 'LineWidth', 2);
    legend_entries{end+1} = sprintf('%s: %.4f%+.4fi', name, real(integrals.(name)), imag(integrals.(name)));
end

% 标记起点和终点
plot(real(z1), imag(z1), 'ko', 'MarkerSize', 8, 'MarkerFaceColor', 'g');
plot(real(z2), imag(z2), 'ks', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
text(real(z1), imag(z1)+0.1, 'Start', 'HorizontalAlignment', 'center');
text(real(z2), imag(z2)+0.1, 'End', 'HorizontalAlignment', 'center');

grid on; axis equal; box on;
xlim([xmin xmax]); ylim([ymin ymax]);
legend(legend_entries, 'Location', 'best');
title(sprintf('%s Integration Paths', P.Title));
xlabel('Re(z)'); ylabel('Im(z)');
try, viz_utils('style', gca); end

% 下图：积分值比较
subplot(2, 1, 2);
integral_values = [];
path_labels = {};
for i = 1:length(path_names)
    name = path_names{i};
    integral_values(end+1) = integrals.(name);
    path_labels{end+1} = name;
end

% 绘制积分值的实部和虚部
x_pos = 1:length(integral_values);
bar_width = 0.35;
bar(x_pos - bar_width/2, real(integral_values), bar_width, 'FaceColor', 'b', 'DisplayName', 'Real part');
hold on;
bar(x_pos + bar_width/2, imag(integral_values), bar_width, 'FaceColor', 'r', 'DisplayName', 'Imaginary part');

set(gca, 'XTick', x_pos, 'XTickLabel', path_labels);
grid on; box on;
legend('Location', 'best');
title('Integral Values Comparison');
ylabel('Integral Value');
try, viz_utils('style', gca); end

% 添加数值标签
for i = 1:length(integral_values)
    val = integral_values(i);
    text(i, real(val), sprintf('%.3f', real(val)), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
    text(i, imag(val), sprintf('%.3f', imag(val)), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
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

function integral_val = compute_path_integral(f, path)
% 计算沿路径的复积分 ∫f(z)dz
if length(path) < 2
    integral_val = 0;
    return;
end

% 使用梯形规则
dz = diff(path);
z_mid = (path(1:end-1) + path(2:end)) / 2;
f_vals = safe_eval(f, z_mid);

integral_val = sum(f_vals .* dz);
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
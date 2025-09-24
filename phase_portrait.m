function [hFig, img] = phase_portrait(fhandle, xrange, yrange, varargin)
% phase_portrait  复函数相位肖像（phase portrait）可视化
%
%   [hFig, img] = phase_portrait(@(z) z.^2, [-2,2], [-2,2])
%
% 将 w=f(z) 的相位 arg(w) 映射为色相 H，幅值 |w| 经对数压缩映射为亮度/饱和度。
% 可选叠加对数等模条纹以强调等势线。
%
% Name-Value 参数：
%   'Resolution'  : [nx ny] 或标量（正方形），默认 800
%   'Clip'        : 幅值对数的裁剪范围，对应 log10(|w|+eps) 的 [low high]，默认自动
%   'Gamma'       : 亮度伽马矫正（>0），默认 0.8
%   'StripeLevel' : 条纹强度（0~1），用于叠加等模条纹，默认 0.15
%   'Title'       : 图标题，默认 ''
%   'SavePath'    : 若非空，保存 PNG 到该路径
%
% 返回：
%   hFig : figure 句柄
%   img  : RGB 图像矩阵（double, 范围 [0,1]）

ip = inputParser;
ip.addRequired('fhandle', @(f) isa(f, 'function_handle'));
ip.addRequired('xrange', @(v) isnumeric(v) && numel(v)==2);
ip.addRequired('yrange', @(v) isnumeric(v) && numel(v)==2);
ip.addParameter('Resolution', 800, @(v) isnumeric(v) && (isscalar(v) || (isvector(v)&&numel(v)==2)));
ip.addParameter('Clip', [], @(v) isempty(v) || (isnumeric(v) && numel(v)==2));
ip.addParameter('Gamma', 0.8, @(v) isnumeric(v) && isscalar(v) && v>0);
ip.addParameter('StripeLevel', 0.15, @(v) isnumeric(v) && isscalar(v) && v>=0);
ip.addParameter('Title', '', @(v) ischar(v) || isstring(v));
ip.addParameter('SavePath', '', @(v) ischar(v) || isstring(v));
ip.parse(fhandle, xrange, yrange, varargin{:});
P = ip.Results;

% 分辨率
if isscalar(P.Resolution)
    nx = P.Resolution; ny = P.Resolution;
else
    nx = P.Resolution(1); ny = P.Resolution(2);
end
nx = max(64, round(nx)); ny = max(64, round(ny));

% 网格采样
x = linspace(xrange(1), xrange(2), nx);
y = linspace(yrange(1), yrange(2), ny);
[X, Y] = meshgrid(x, y);
Z = X + 1i*Y;

% 计算 w = f(Z)
W = safe_eval(P.fhandle, Z);
A = angle(W);               % 相位 [-pi, pi]
R = abs(W);                 % 幅值
L = log10(R + eps);         % 对数幅值

% 自动裁剪范围（去除极端）
if isempty(P.Clip)
    v = L(isfinite(L));
    if isempty(v)
        lo = -2; hi = 2;
    else
        p1 = pct(v, 5);
        p2 = pct(v, 95);
        lo = p1; hi = p2;
        if ~isfinite(lo) || ~isfinite(hi) || lo==hi
            lo = min(v); hi = max(v);
            if lo==hi
                lo = lo-1; hi = hi+1;
            end
        end
    end
else
    lo = P.Clip(1); hi = P.Clip(2);
end

% 归一化亮度与饱和度
V = (L - lo) / (hi - lo); V = min(max(V, 0), 1);
S = 0.9; % 固定较高饱和度

% 条纹：在 log10 幅值空间加周期纹理
if P.StripeLevel > 0
    stripes = 0.5 + 0.5*cos(2*pi*(L - lo));
    V = (1 - P.StripeLevel)*V + P.StripeLevel*stripes.*V;
end

% 相位到色相（[0,1]）
H = mod((A + pi)/(2*pi), 1);

% HSV->RGB
HSV = cat(3, H, S*ones(size(H)), V.^P.Gamma);
img = hsv2rgb(HSV);
% 对于 NaN/Inf 区域用白色（逐通道处理）
mask = ~isfinite(W);
if any(mask(:))
    for c = 1:3
        ch = img(:,:,c);
        ch(mask) = 1;
        img(:,:,c) = ch;
    end
end

% 显示
hFig = figure('Color','w');
try, viz_utils('figure', hFig); end
image(x, y, img); axis image; set(gca,'YDir','normal');
title(strtrim(P.Title)); xlabel('Re(z)'); ylabel('Im(z)');
try, viz_utils('style', gca); end

if ~isempty(P.SavePath)
    try
        viz_utils('export', hFig, P.SavePath);
    catch
        save_png(hFig, P.SavePath);
    end
end

end

function W = safe_eval(f, Z)
try
    W = f(Z);
catch
    W = arrayfun(@(z) safe_scalar(f, z), Z);
end
W(~isfinite(W)) = NaN;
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

% 百分位数的轻量实现（若有 prctile 则使用，否则纯 MATLAB 实现）
function val = pct(v, p)
if exist('prctile','file')==2 %#ok<EXIST>
    val = prctile(v, p);
    return;
end
v = sort(v(:));
n = numel(v);
if n==0, val = NaN; return; end
pp = p/100;
if pp<=0, val = v(1); return; end
if pp>=1, val = v(end); return; end
idx = 1 + (n-1)*pp;
i0 = floor(idx); i1 = ceil(idx);
if i0==i1
    val = v(i0);
else
    t = idx - i0;
    val = (1-t)*v(i0) + t*v(i1);
end
end
try
    exportgraphics(fig, path, 'Resolution', 200);
catch
    set(fig, 'PaperPositionMode','auto');
    print(fig, path, '-dpng', '-r200');
end
end

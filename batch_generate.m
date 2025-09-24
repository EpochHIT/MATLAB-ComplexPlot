function batch_generate(mode, outRoot)
% batch_generate  一键批量生成初等函数的可视化图像
%
% 用法：
%   batch_generate('mapping');
%   batch_generate('color');
%   batch_generate('derivative');
%   batch_generate('integral');
%   batch_generate('phase');
%
% 参数：
%   mode    : 分析类型（上面五选一）
%   outRoot : 输出根目录（默认 ./plots/<mode>）

if nargin < 1 || isempty(mode)
    mode = 'mapping';
end
if nargin < 2 || isempty(outRoot)
    outRoot = fullfile(fileparts(mfilename('fullpath')), 'plots', mode);
end
if exist(outRoot,'dir')==0
    mkdir(outRoot);
end

funcs = function_library();

fprintf('批量生成类型: %s\n输出目录: %s\n', mode, outRoot);

for i = 1:numel(funcs)
    fn = funcs(i);
    name = fn.name; f = fn.handle; dom = fn.domain; desc = fn.desc; helper = fn.helperStyle;
    xrange = dom(1:2); yrange = dom(3:4);
    fprintf(' [%2d/%2d] %s ...\n', i, numel(funcs), desc);
    try
        switch lower(mode)
            case 'mapping'
                path = fullfile(outRoot, sprintf('map_%s.png', name));
                plot_mapping(f, xrange, yrange, 'Title', desc, 'NumLines', 14, 'Samples', 500, ...
                    'ShowContours', true, 'RectHelpers', true, 'RectCount', 8, 'SavePath', path);
            case 'color'
                path = fullfile(outRoot, sprintf('color_%s.png', name));
                plot_color_tracking(f, xrange, yrange, 'Title', desc, 'GridRes', [60 60], ...
                    'LineStyle', 'rect', 'HelperDensity', 10, 'SavePath', path);
            case 'derivative'
                path = fullfile(outRoot, sprintf('derivative_%s.png', name));
                plot_derivative_analysis(f, xrange, yrange, 'Title', desc, 'Resolution', [140 140], ...
                    'ShowVectors', true, 'SavePath', path);
            case 'integral'
                path = fullfile(outRoot, sprintf('integral_%s.png', name));
                z1 = complex(xrange(1)*0.6, yrange(1)*0.6);
                z2 = complex(xrange(2)*0.6, yrange(2)*0.6);
                plot_integral_analysis(f, z1, z2, 'Title', desc, 'PlotDomain', [xrange yrange], 'SavePath', path);
            case 'phase'
                path = fullfile(outRoot, sprintf('phase_%s.png', name));
                phase_portrait(f, xrange, yrange, 'Title', sprintf('Phase: %s', desc), 'Resolution', 900, 'SavePath', path);
            otherwise
                error('未知 mode: %s', mode);
        end
    catch ME
        warning('生成 %s 时出错：%s', name, ME.message);
    end
end

fprintf('完成。所有图片已输出到：%s\n', outRoot);
end

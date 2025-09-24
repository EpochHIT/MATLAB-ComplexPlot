function comprehensive_function_explorer()
% comprehensive_function_explorer  复函数综合学习工具
%
% 交互式探索复函数的各种性质：
% - 颜色追踪映射
% - 导数分析
% - 积分分析
% - 相位肖像
%
% 用法：
%   >> comprehensive_function_explorer

outDir = fullfile(fileparts(mfilename('fullpath')), 'plots');
if exist(outDir, 'dir')==0
    mkdir(outDir);
end

% 定义函数库
functions = {
    % 名称,     函数句柄,           建议域,      描述
    'identity', @(z) z,             [-3 3 -3 3], '恒等函数 f(z) = z', 'cartesian'
    'square',   @(z) z.^2,          [-3 3 -3 3], '平方函数 f(z) = z^2', 'polar'
    'cube',     @(z) z.^3,          [-2 2 -2 2], '立方函数 f(z) = z^3', 'polar'
    'sqrt',     @(z) sqrt(z),       [-4 4 -4 4], '平方根 f(z) = √z (主分支)', 'polar'
    'inverse',  @(z) 1./z,          [-3 3 -3 3], '倒数 f(z) = 1/z', 'polar'
    'exp',      @(z) exp(z),        [-3 3 -3 3], '指数函数 f(z) = e^z', 'polar'
    'log',      @(z) log(z),        [-4 4 -4 4], '对数函数 f(z) = ln(z) (主分支)', 'polar'
    'sin',      @(z) sin(z),        [-4 4 -4 4], '正弦函数 f(z) = sin(z)', 'cartesian'
    'cos',      @(z) cos(z),        [-4 4 -4 4], '余弦函数 f(z) = cos(z)', 'cartesian'
    'tan',      @(z) tan(z),        [-2 2 -2 2], '正切函数 f(z) = tan(z)', 'cartesian'
    'sinh',     @(z) sinh(z),       [-3 3 -3 3], '双曲正弦 f(z) = sinh(z)', 'cartesian'
    'cosh',     @(z) cosh(z),       [-3 3 -3 3], '双曲余弦 f(z) = cosh(z)', 'cartesian'
    'moebius',  @(z) (z-1i)./(z+1i), [-3 3 -3 3], 'Möbius变换 f(z) = (z-i)/(z+i)', 'polar'
    };

fprintf('\n=== 复函数综合学习工具 ===\n\n');
fprintf('可用函数：\n');
for i = 1:size(functions, 1)
    fprintf('%2d. %s - %s\n', i, functions{i,1}, functions{i,4});
end
fprintf('\n');

while true
    fprintf('请选择要分析的函数 (1-%d)，或输入 0 退出：', size(functions,1));
    choice = input('');
    
    if isempty(choice) || choice == 0
        fprintf('退出程序。\n');
        break;
    end
    
    if choice < 1 || choice > size(functions,1)
        fprintf('无效选择，请重试。\n');
        continue;
    end
    
    % 获取选中的函数
    func_name = functions{choice, 1};
    func_handle = functions{choice, 2};
    domain = functions{choice, 3};
    description = functions{choice, 4};
    line_style = functions{choice, 5};
    
    fprintf('\n正在分析：%s\n', description);
    
    % 分析模式选择
    fprintf('\n选择分析模式：\n');
    fprintf('1. 颜色追踪映射\n');
    fprintf('2. 导数分析\n');
    fprintf('3. 积分分析\n');
    fprintf('4. 相位肖像\n');
    fprintf('5. 全面分析（生成所有图像）\n');
    fprintf('6. 一键批量导出（选择一个分析类型，遍历所有函数）\n');
    
    mode = input('请选择模式 (1-6)：');
    
    xrange = domain(1:2);
    yrange = domain(3:4);
    
    switch mode
        case 1
            % 颜色追踪映射
            fprintf('生成颜色追踪映射...\n');
            h1 = plot_color_tracking(func_handle, xrange, yrange, ...
                'Title', sprintf('%s', description), ...
                'GridRes', [40 40], ...
                'LineStyle', 'rect', ...
                'SavePath', fullfile(outDir, sprintf('color_tracking_%s.png', func_name)));
            
        case 2
            % 导数分析
            fprintf('生成导数分析...\n');
            h2 = plot_derivative_analysis(func_handle, xrange, yrange, ...
                'Title', sprintf('%s', description), ...
                'Resolution', [120 120], ...
                'ShowVectors', true, ...
                'SavePath', fullfile(outDir, sprintf('derivative_%s.png', func_name)));
            
        case 3
            % 积分分析
            fprintf('设置积分路径...\n');
            z1 = complex(xrange(1)*0.7, yrange(1)*0.7);
            z2 = complex(xrange(2)*0.7, yrange(2)*0.7);
            
            h3 = plot_integral_analysis(func_handle, z1, z2, ...
                'Title', sprintf('%s', description), ...
                'PlotDomain', [xrange yrange], ...
                'SavePath', fullfile(outDir, sprintf('integral_%s.png', func_name)));
            
        case 4
            % 相位肖像
            fprintf('生成相位肖像...\n');
            [h4, ~] = phase_portrait(func_handle, xrange, yrange, ...
                'Title', sprintf('Phase Portrait: %s', description), ...
                'Resolution', 600, ...
                'SavePath', fullfile(outDir, sprintf('phase_%s.png', func_name)));
            
        case 5
            % 全面分析
            fprintf('生成全面分析（这可能需要一些时间）...\n');
            
            % 颜色追踪
            h1 = plot_color_tracking(func_handle, xrange, yrange, ...
                'Title', description, 'GridRes', [40 40], ...
                'LineStyle', 'rect', ...
                'SavePath', fullfile(outDir, sprintf('color_tracking_%s.png', func_name)));
            
            % 导数分析
            h2 = plot_derivative_analysis(func_handle, xrange, yrange, ...
                'Title', description, 'Resolution', [120 120], ...
                'ShowVectors', true, ...
                'SavePath', fullfile(outDir, sprintf('derivative_%s.png', func_name)));
            
            % 积分分析
            z1 = complex(xrange(1)*0.7, yrange(1)*0.7);
            z2 = complex(xrange(2)*0.7, yrange(2)*0.7);
            h3 = plot_integral_analysis(func_handle, z1, z2, ...
                'Title', description, 'PlotDomain', [xrange yrange], ...
                'SavePath', fullfile(outDir, sprintf('integral_%s.png', func_name)));
            
            % 相位肖像
            [h4, ~] = phase_portrait(func_handle, xrange, yrange, ...
                'Title', sprintf('Phase Portrait: %s', description), ...
                'Resolution', 600, ...
                'SavePath', fullfile(outDir, sprintf('phase_%s.png', func_name)));
            
            fprintf('所有分析图像已保存到 %s\n', outDir);
        case 6
            fprintf('\n批量模式：\n  1-mapping  2-color  3-derivative  4-integral  5-phase\n');
            m = input('请选择一个批量类型编号：');
            types = {'mapping','color','derivative','integral','phase'};
            if isempty(m) || m<1 || m>numel(types)
                fprintf('取消。\n');
            else
                batch_generate(types{m});
            end
            
        otherwise
            fprintf('无效模式，请重试。\n');
            continue;
    end
    
    fprintf('分析完成！\n');
    fprintf('要继续分析其他函数吗？\n');
end

fprintf('\n学习提示：\n');
fprintf('- 颜色追踪：观察同色点在变换后的位置，理解映射的几何性质\n');
fprintf('- 导数分析：红色圆圈=零点，红色三角=极点，颜色深浅=放大率\n');
fprintf('- 积分分析：比较不同路径的积分值，验证路径无关性\n');
fprintf('- 相位肖像：颜色=相位，亮度=幅值，条纹=等模线\n');
fprintf('\n所有图像保存在：%s\n', outDir);

end
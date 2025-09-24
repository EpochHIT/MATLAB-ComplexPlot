% test_single_function.m - 测试单个函数的可视化效果
% 
% 用法：在 complex-visualizer 目录下运行此脚本

% 测试 z^2 函数
fprintf('测试 f(z) = z^2 的可视化...\n');
h1 = plot_mapping(@(z) z.^2, [-2, 2], [-2, 2], ...
    'Title', 'f(z) = z^2', ...
    'NumLines', 12, 'Samples', 400);

fprintf('图像已生成。你现在可以看到：\n');
fprintf('  左栏：z平面的网格 + 函数等高线（蓝虚线=模长，红点线=相位）\n');
fprintf('  中栏：z平面的相位肖像\n');
fprintf('  右栏：w平面的网格映射\n');
fprintf('按任意键测试下一个函数...\n');
pause;

% 测试 1/z 函数（有奇点）
fprintf('测试 f(z) = 1/z 的可视化（注意奇点处理）...\n');
h2 = plot_mapping(@(z) 1./z, [-3, 3], [-3, 3], ...
    'Title', 'f(z) = 1/z', ...
    'NumLines', 14, 'Samples', 500);

fprintf('按任意键测试下一个函数...\n');
pause;

% 测试 log(z) 函数（有分支切割）
fprintf('测试 f(z) = log(z) 的可视化（注意分支切割）...\n');
h3 = plot_mapping(@(z) log(z), [-4, 4], [-4, 4], ...
    'Title', 'f(z) = log(z)', ...
    'NumLines', 12, 'Samples', 600);

fprintf('测试完成！现在你可以看到函数在原坐标系中的行为了。\n');
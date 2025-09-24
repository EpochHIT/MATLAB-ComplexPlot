function viz_utils(cmd, varargin)
% viz_utils  可视化统一样式与工具
% 用法：
%   viz_utils('style', gca)          % 应用统一轴样式
%   viz_utils('figure', gcf)         % 应用统一图样式
%   viz_utils('export', fig, path)   % 高分辨率导出 PNG

switch lower(cmd)
    case 'style'
        ax = varargin{1};
        if ~ishandle(ax), return; end
        set(ax, 'FontName','Segoe UI', 'FontSize',11, ...
            'LineWidth',0.8, 'Box','on', 'Layer','top');
        grid(ax, 'on'); grid(ax,'minor');
    case 'figure'
        fig = varargin{1};
        if ~ishandle(fig), return; end
        set(fig, 'Color','w');
    case 'export'
        fig = varargin{1}; path = varargin{2};
        [folder, ~, ~] = fileparts(char(path));
        if ~isempty(folder) && exist(folder,'dir')==0
            mkdir(folder);
        end
        try
            exportgraphics(fig, path, 'Resolution', 300, 'BackgroundColor','white');
        catch
            set(fig,'PaperPositionMode','auto');
            print(fig, path, '-dpng', '-r300');
        end
    otherwise
        error('Unknown cmd: %s', cmd);
end

end

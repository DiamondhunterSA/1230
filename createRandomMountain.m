function [x, y] = createRandomMountain(width, height)
    % 创建随机山的形状
    num_points = 6; % 山的点数
    x = linspace(0, width, num_points);
    
    % 随机生成山的高度点
    y_base = zeros(1, num_points);
    y_base(2:end-1) = rand(1, num_points-2) * height;
    
    % 确保中间部分较高（平顶效果）
    mid_point = floor(num_points/2);
    y_base(mid_point) = height * (0.8 + 0.2*rand()); % 中间点最高
    y_base(mid_point-1) = height * (0.7 + 0.2*rand());
    y_base(mid_point+1) = height * (0.7 + 0.2*rand());
    
    % 平滑处理
    if exist('smoothdata', 'file')
        y = smoothdata(y_base, 'movmean', 2);
    else
        % 如果smoothdata不可用，使用简单的移动平均
        y = y_base;
        for i = 2:length(y_base)-1
            y(i) = (y_base(i-1) + y_base(i) + y_base(i+1)) / 3;
        end
    end
    
    % 确保起点和终点在地面上
    y(1) = 0;
    y(end) = 0;
end
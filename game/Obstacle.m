classdef Obstacle < handle
    properties
        x
        y
        width
        height
        velocity
        type % 可能用于区分不同障碍物
        image
    end

    methods
        function obj = Obstacle(groundLevel, type)
            if nargin < 2
                type = 1;
            end
            obj.type = type;
            obj.width = 30;
            obj.height = 50;
            obj.x = 800; % 从屏幕右侧出现
            obj.y = groundLevel;
            obj.velocity = -10; % 向左移动的速度
        end

        function update(obj)
            obj.x = obj.x + obj.velocity;
        end

        function draw(obj, ax)
            if isempty(obj.image)
                rectangle(ax, 'Position', [obj.x, obj.y, obj.width, obj.height], ...
                          'FaceColor', 'red');
            else
                image(ax, [obj.x, obj.x+obj.width], [obj.y, obj.y+obj.height], obj.image);
            end
        end

        function isOffScreen = isOffScreen(obj)
            % 判断障碍物是否离开屏幕（左侧）
            isOffScreen = obj.x + obj.width < 0;
        end
    end
end
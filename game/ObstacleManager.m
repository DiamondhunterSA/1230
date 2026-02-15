classdef ObstacleManager < handle
    properties
        ax
        obstacles
        obstacleImages
        appPath
        groundLevel
    end
    
    methods
        function obj = ObstacleManager(axesHandle, appPath, groundLevel)
            obj.ax = axesHandle;
            obj.appPath = appPath;
            obj.groundLevel = groundLevel;
            obj.obstacles = {};
            obj.loadObstacleImages();
        end
        
        function loadObstacleImages(obj)
            % 加载障碍物图片
            obj.obstacleImages = {};
            
            try
                % 地面障碍物
                groundPath = fullfile(obj.appPath, 'resources', 'images', 'obstacle_ground.png');
                if exist(groundPath, 'file')
                    [img, ~, alpha] = imread(groundPath);
                    img = flipud(img); % 翻转以正确显示
                    if ~isempty(alpha)
                        alpha = flipud(alpha);
                    end
                    obj.obstacleImages{1} = struct('img', img, 'alpha', alpha, 'type', 'ground');
                end
                
                % 空中障碍物
                airPath = fullfile(obj.appPath, 'resources', 'images', 'obstacle_air.png');
                if exist(airPath, 'file')
                    [img, ~, alpha] = imread(airPath);
                    img = flipud(img);
                    if ~isempty(alpha)
                        alpha = flipud(alpha);
                    end
                    obj.obstacleImages{2} = struct('img', img, 'alpha', alpha, 'type', 'air');
                end
                
            catch ME
                fprintf('加载障碍物图片失败: %s\n', ME.message);
            end
            
            % 如果没有找到图片，创建默认障碍物
            if isempty(obj.obstacleImages)
                obj.createDefaultObstacles();
            end
        end
        
        function createDefaultObstacles(obj)
            % 创建默认障碍物（矩形）
            obj.obstacleImages{1} = struct('img', [], 'alpha', [], 'type', 'ground');
            obj.obstacleImages{2} = struct('img', [], 'alpha', [], 'type', 'air');
        end
        
        function spawnObstacle(obj, type, count)
            % 生成障碍物
            for i = 1:count
                obstacle = struct();
                obstacle.type = type;
                obstacle.x = 800 + rand() * 100; % 初始位置在屏幕外
                obstacle.speed = 6 + rand() * 4; % 随机速度
                obstacle.width = 40;
                obstacle.height = 40;
                
                % 根据类型设置位置
                if strcmp(type, 'ground')
                    obstacle.y = obj.groundLevel;
                else
                    % 空中障碍物随机高度
                    obstacle.y = obj.groundLevel + 50 + rand() * 200;
                end
                
                % 创建图形对象
                obstacle.graphic = obj.createObstacleGraphic(obstacle);
                
                obj.obstacles{end+1} = obstacle;
            end
        end
        
        function graphic = createObstacleGraphic(obj, obstacle)
            % 创建障碍物图形对象
            imgIndex = find(strcmp({obj.obstacleImages.type}, obstacle.type), 1);
            
            if ~isempty(imgIndex) && ~isempty(obj.obstacleImages{imgIndex}.img)
                % 使用图片
                imgData = obj.obstacleImages{imgIndex}.img;
                alphaData = obj.obstacleImages{imgIndex}.alpha;
                
                % 调整大小
                imgResized = imresize(imgData, [obstacle.height, obstacle.width]);
                
                graphic = image(obj.ax, ...
                    'CData', imgResized, ...
                    'XData', [obstacle.x, obstacle.x + obstacle.width], ...
                    'YData', [obstacle.y, obstacle.y + obstacle.height]);
                
                if ~isempty(alphaData)
                    alphaResized = imresize(alphaData, [obstacle.height, obstacle.width]);
                    graphic.AlphaData = alphaResized;
                end
            else
                % 使用矩形
                if strcmp(obstacle.type, 'ground')
                    color = 'red';
                else
                    color = 'yellow';
                end
                
                graphic = rectangle(obj.ax, ...
                    'Position', [obstacle.x, obstacle.y, obstacle.width, obstacle.height], ...
                    'FaceColor', color, ...
                    'EdgeColor', 'none');
            end
        end
        
        function updateObstacles(obj)
            % 更新所有障碍物位置
            obstaclesToRemove = [];
            
            for i = 1:length(obj.obstacles)
                obstacle = obj.obstacles{i};
                obstacle.x = obstacle.x - obstacle.speed;
                
                % 更新图形位置
                if strcmp(obstacle.graphic.Type, 'image')
                    obstacle.graphic.XData = [obstacle.x, obstacle.x + obstacle.width];
                else
                    obstacle.graphic.Position(1) = obstacle.x;
                end
                
                % 检查是否移出屏幕
                if obstacle.x < -100
                    obstaclesToRemove(end+1) = i;
                    delete(obstacle.graphic);
                else
                    obj.obstacles{i} = obstacle;
                end
            end
            
            % 移除移出屏幕的障碍物
            if ~isempty(obstaclesToRemove)
                obj.obstacles(obstaclesToRemove) = [];
            end
        end
        
        function collision = checkCollisions(obj, playerX, playerY, playerWidth, playerHeight)
            % 检查与所有障碍物的碰撞
            collision = false;
            
            for i = 1:length(obj.obstacles)
                obstacle = obj.obstacles{i};
                
                if (playerX < obstacle.x + obstacle.width) && ...
                   (playerX + playerWidth > obstacle.x) && ...
                   (playerY < obstacle.y + obstacle.height) && ...
                   (playerY + playerHeight > obstacle.y)
                    collision = true;
                    return;
                end
            end
        end
        
        function removeAll(obj)
            % 移除所有障碍物
            for i = 1:length(obj.obstacles)
                if isvalid(obj.obstacles{i}.graphic)
                    delete(obj.obstacles{i}.graphic);
                end
            end
            obj.obstacles = {};
        end
        
        function count = getObstacleCount(obj)
            count = length(obj.obstacles);
        end
    end
end
classdef GameManager < handle
    properties
        player
        obstacles
        gameTimer
        score
        gameSpeed
        isRunning
        groundLevel
        spawnCounter
        spawnRate
        
        % UI相关
        ax
        scoreText
    end
    
    methods
        function obj = GameManager(axesHandle)
            obj.ax = axesHandle;
            obj.groundLevel = 50;
            obj.score = 0;
            obj.gameSpeed = 5;
            obj.isRunning = false;
            obj.spawnCounter = 0;
            obj.spawnRate = 100; % 数值越大，生成频率越低
            
            % 初始化玩家
            obj.player = game.Player(100, obj.groundLevel);
            obj.obstacles = game.Obstacle.empty;
            
            % 设置游戏区域
            setupGameArea(obj);
        end
        
        function setupGameArea(obj)
            cla(obj.ax);
            axis(obj.ax, 'equal');
            xlim(obj.ax, [0, 800]);
            ylim(obj.ax, [0, 600]);
            hold(obj.ax, 'on');
            
            % 绘制地面
            ground = rectangle(obj.ax, 'Position', [0, 0, 800, obj.groundLevel], ...
                'FaceColor', [0.4, 0.2, 0.1], 'EdgeColor', 'none');
            
            % 分数显示
            obj.scoreText = text(obj.ax, 650, 550, sprintf('Score: %d', obj.score), ...
                'FontSize', 16, 'Color', 'black', 'FontWeight', 'bold');
        end
        
        function startGame(obj)
            obj.isRunning = true;
            obj.score = 0;
            obj.gameSpeed = 5;
            
            % 清空现有障碍物
            obj.obstacles = game.Obstacle.empty;
            
            % 创建定时器（游戏循环）
            obj.gameTimer = timer('ExecutionMode', 'fixedRate', ...
                'Period', 0.03, ... % 约30fps
                'TimerFcn', @(~,~) obj.gameLoop());
            start(obj.gameTimer);
        end
        
        function gameLoop(obj)
            if ~obj.isRunning
                return;
            end
            
            % 更新玩家
            obj.player.update(obj.groundLevel);
            
            % 更新障碍物
            activeObstacles = [];
            for i = 1:length(obj.obstacles)
                obstacle = obj.obstacles(i);
                obstacle.update();
                
                if obstacle.isActive
                    activeObstacles = [activeObstacles, obstacle];
                    
                    % 碰撞检测
                    if checkCollision(obj.player, obstacle)
                        obj.gameOver();
                        return;
                    end
                else
                    delete(obstacle);
                end
            end
            obj.obstacles = activeObstacles;
            
            % 生成新障碍物
            obj.spawnCounter = obj.spawnCounter + 1;
            if obj.spawnCounter >= obj.spawnRate && rand() < 0.3
                obj.spawnObstacle();
                obj.spawnCounter = 0;
            end
            
            % 更新分数和速度
            obj.score = obj.score + 1;
            obj.gameSpeed = 5 + floor(obj.score / 500); % 每500分加速一次
            
            % 重绘
            obj.redraw();
        end
        
        function spawnObstacle(obj)
            obstacleType = randi(3); % 随机选择障碍物类型
            newObstacle = game.Obstacle(800, obj.groundLevel, obj.gameSpeed, obstacleType);
            obj.obstacles = [obj.obstacles, newObstacle];
        end
        
        function collision = checkCollision(obj, player, obstacle)
            collision = player.x < obstacle.x + obstacle.width && ...
                       player.x + player.width > obstacle.x && ...
                       player.y < obstacle.y + obstacle.height && ...
                       player.y + player.height > obstacle.y;
        end
        
        function redraw(obj)
            % 更新玩家
            obj.player.draw(obj.ax);
            
            % 更新障碍物
            for i = 1:length(obj.obstacles)
                obj.obstacles(i).draw(obj.ax);
            end
            
            % 更新分数显示
            obj.scoreText.String = sprintf('Score: %d\nSpeed: %.1f', obj.score, obj.gameSpeed);
            
            drawnow;
        end
        
        function jump(obj)
            if obj.isRunning
                obj.player.jump();
            end
        end
        
        function gameOver(obj)
            obj.isRunning = false;
            stop(obj.gameTimer);
            
            % 显示游戏结束信息
            text(obj.ax, 400, 300, 'GAME OVER', ...
                'FontSize', 36, 'Color', 'red', 'HorizontalAlignment', 'center', ...
                'FontWeight', 'bold');
            text(obj.ax, 400, 250, sprintf('Final Score: %d', obj.score), ...
                'FontSize', 24, 'Color', 'black', 'HorizontalAlignment', 'center');
        end
        
        function delete(obj)
            if ~isempty(obj.gameTimer)
                stop(obj.gameTimer);
                delete(obj.gameTimer);
            end
        end
    end
end
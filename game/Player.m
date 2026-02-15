classdef Player < handle
    properties
        % 位置和大小
        x
        y
        width
        height
        
        % 物理属性
        velocityY
        isJumping
        jumpPower
        gravity
        
        % 图形对象
        sprite
        imageData
    end
    
    methods
        function obj = Player(startX, startY)
            % 初始化玩家属性
            obj.x = startX;
            obj.y = startY;
            obj.width = 40;
            obj.height = 60;
            obj.velocityY = 0;
            obj.isJumping = false;
            obj.jumpPower = 15;
            obj.gravity = 0.8;
            
            % 创建玩家图形（可以用矩形或图片）
            obj.sprite = [];
        end
        
        function jump(obj)
            if ~obj.isJumping
                obj.velocityY = obj.jumpPower;
                obj.isJumping = true;
            end
        end
        
        function update(obj, groundLevel)
            % 应用重力
            obj.velocityY = obj.velocityY - obj.gravity;
            obj.y = obj.y + obj.velocityY;
            
            % 检查是否落地
            if obj.y <= groundLevel
                obj.y = groundLevel;
                obj.velocityY = 0;
                obj.isJumping = false;
            end
        end
        
        function draw(obj, ax)
            % 如果sprite不存在，创建它
            if isempty(obj.sprite) || ~isvalid(obj.sprite)
                % 使用矩形表示玩家
                obj.sprite = rectangle(ax, 'Position', [obj.x, obj.y, obj.width, obj.height], ...
                    'FaceColor', 'blue', 'EdgeColor', 'none');
            else
                % 更新位置
                obj.sprite.Position = [obj.x, obj.y, obj.width, obj.height];
            end
        end
        
        function delete(obj)
            % 清理图形对象
            if ~isempty(obj.sprite) && isvalid(obj.sprite)
                delete(obj.sprite);
            end
        end
    end
end
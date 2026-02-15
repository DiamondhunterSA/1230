            % 确保色调值在0-1之间
            tintValue=0.9;
            tintValue = max(0, min(1, tintValue));

            % 计算混合颜色
            if tintValue <= 0.33
                % 冷色到中性色过渡
                t = (tintValue / 0.33);
                color1 = [0.8, 0.9, 1.0];  % 冷色
                color2 = [0.9, 0.95, 0.95]; % 中性色
            elseif tintValue <= 0.67
                % 中性色到暖色过渡
                t = ((tintValue - 0.33) / 0.34);
                color1 = [0.9, 0.95, 0.95]; % 中性色
                color2 = [1.0, 0.95, 0.85]; % 暖色
            else
                % 暖色到紫色调过渡
                t = ((tintValue - 0.67) / 0.33);
                color1 = [1.0, 0.95, 0.85]; % 暖色
                color2 = [0.95, 0.9, 1.0];  % 紫色调
            end

            % 线性插值计算最终颜色 (使用 .* 确保是逐元素运算)
            mixedColor = color1 * (1 - t) + color2 * t
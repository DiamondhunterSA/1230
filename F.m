function V = F(p)
V = [];
    if abs(diff(p)) > 8e-3
    Z = p + .5i*diff(p)*[4; 4 - 1i + 1i^cos(283*norm(p))^.5];
        V = [p(1); F(Z(1:2)); F(Z(2:3)); p(2)];
        end
end

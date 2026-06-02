function h = srrcManual(beta, span, sps)
%SRRCMANUAL Pulso square-root raised cosine calculado manualmente.

    n = -span*sps : span*sps;
    tau = n / sps;
    h = zeros(size(tau));
    tol = 1e-12;

    for i = 1:numel(tau)
        x = tau(i);
        if beta == 0
            if abs(x) < tol
                val = 1;
            else
                val = sin(pi*x)/(pi*x);
            end
        elseif abs(x) < tol
            val = 1 - beta + 4*beta/pi;
        elseif abs(abs(x) - 1/(4*beta)) < 1e-10
            val = (beta/sqrt(2))*((1 + 2/pi)*sin(pi/(4*beta)) + (1 - 2/pi)*cos(pi/(4*beta)));
        else
            num = sin(pi*x*(1-beta)) + 4*beta*x*cos(pi*x*(1+beta));
            den = pi*x*(1 - (4*beta*x)^2);
            val = num/den;
        end
        h(i) = val / sps;
    end

    energia = sum(abs(h).^2);
    assertCond(energia > 0 && isfinite(energia), 'SRRC:Energia', 'Energia invalida en SRRC.');
    h = h / sqrt(energia);
end

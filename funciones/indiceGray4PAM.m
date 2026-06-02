function idx = indiceGray4PAM(b1, b2)
%INDICEGRAY4PAM Devuelve indice de nivel 4-PAM para pares Gray.
    if b1 == 0 && b2 == 0
        idx = 1;
    elseif b1 == 0 && b2 == 1
        idx = 2;
    elseif b1 == 1 && b2 == 1
        idx = 3;
    elseif b1 == 1 && b2 == 0
        idx = 4;
    else
        error('QAM:BitGray', 'Par de bits Gray invalido.');
    end
end

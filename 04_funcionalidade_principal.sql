USE viacao_calango;

DROP PROCEDURE IF EXISTS sp_vender_passagem;

DELIMITER $$

CREATE PROCEDURE sp_vender_passagem(
    IN p_viagem INT,
    IN p_passageiro INT,
    IN p_embarque INT,
    IN p_desembarque INT,
    IN p_poltrona INT,
    IN p_canal VARCHAR(10),
    IN p_funcionario INT,
    IN p_forma VARCHAR(10),
    IN p_data_compra DATETIME
)
BEGIN
    DECLARE venda_rota INT;
    DECLARE venda_partida DATETIME;
    DECLARE venda_capacidade INT;
    DECLARE venda_valor_km DECIMAL(6,2);
    DECLARE venda_desconto_rota DECIMAL(5,2);
    DECLARE venda_ordem_embarque INT;
    DECLARE venda_ordem_desembarque INT;
    DECLARE venda_ultima_ordem INT;
    DECLARE venda_km_embarque DECIMAL(8,1);
    DECLARE venda_km_desembarque DECIMAL(8,1);
    DECLARE venda_ocupada INT;
    DECLARE venda_id_desconto INT DEFAULT NULL;
    DECLARE venda_desconto_antecedencia DECIMAL(5,2) DEFAULT 0;
    DECLARE venda_rota_completa BOOLEAN DEFAULT FALSE;
    DECLARE venda_valor DECIMAL(10,2);

    --  Conferir a forma de pagamento
    IF (p_canal = 'INTERNET' AND p_forma <> 'CARTAO') OR (p_canal = 'GUICHE' AND p_forma <> 'DINHEIRO') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Internet paga com cartão e guichê paga em dinheiro.';
    END IF;

    -- Buscar os dados da viagem
    SELECT v.id_rota, v.data_hora_partida, o.capacidade, t.valor_km, r.desconto_rota_completa
    INTO venda_rota, venda_partida, venda_capacidade, venda_valor_km, venda_desconto_rota
    FROM Viagem v
    JOIN Onibus o ON o.id_onibus = v.id_onibus
    JOIN TipoOnibus t ON t.id_tipo = o.id_tipo
    JOIN Rota r ON r.id_rota = v.id_rota
    WHERE v.id_viagem = p_viagem;

    -- Conferir a poltrona no ônibus
    IF p_poltrona > venda_capacidade THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Poltrona maior que a capacidade do ônibus.';
    END IF;

    -- Conferir o trecho
    SELECT ordem, km_desde_origem INTO venda_ordem_embarque, venda_km_embarque
    FROM RotaParada WHERE id_rota = venda_rota AND id_local = p_embarque;

    SELECT ordem, km_desde_origem INTO venda_ordem_desembarque, venda_km_desembarque
    FROM RotaParada WHERE id_rota = venda_rota AND id_local = p_desembarque;

    SELECT MAX(ordem) INTO venda_ultima_ordem
    FROM RotaParada WHERE id_rota = venda_rota;

    IF venda_ordem_embarque IS NULL OR venda_ordem_desembarque IS NULL OR venda_ordem_embarque >= venda_ordem_desembarque THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Trecho inválido para esta viagem.';
    END IF;

    -- Conferir se a poltrona está livre no trecho
    SELECT COUNT(*) INTO venda_ocupada
    FROM Passagem p
    JOIN RotaParada e ON e.id_rota = venda_rota AND e.id_local = p.id_local_embarque
    JOIN RotaParada d ON d.id_rota = venda_rota AND d.id_local = p.id_local_desembarque
    WHERE p.id_viagem = p_viagem
      AND p.poltrona = p_poltrona
      AND e.ordem < venda_ordem_desembarque
      AND d.ordem > venda_ordem_embarque;

    IF venda_ocupada > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Poltrona já vendida para parte deste trecho.';
    END IF;

    -- Ver se é rota completa
    IF venda_ordem_embarque = 1 AND venda_ordem_desembarque = venda_ultima_ordem THEN
        SET venda_rota_completa = TRUE;
    END IF;

    -- Buscar o desconto de antecedência
    SELECT id_desconto, percentual_desconto INTO venda_id_desconto, venda_desconto_antecedencia
    FROM DescontoAntecedencia
    WHERE dias_minimos <= DATEDIFF(venda_partida, p_data_compra)
    ORDER BY dias_minimos DESC
    LIMIT 1;

    -- Calcular o preço
    SET venda_valor = (venda_km_desembarque - venda_km_embarque) * venda_valor_km
                  * (1 - IF(venda_rota_completa, venda_desconto_rota, 0) / 100)
                  * (1 - venda_desconto_antecedencia / 100);

    -- Gravar a passagem e o pagamento
    INSERT INTO Passagem (poltrona, data_compra, valor_final, rota_completa, canal_venda,
                          id_viagem, id_passageiro, id_local_embarque, id_local_desembarque,
                          id_funcionario, id_desconto)
    VALUES (p_poltrona, p_data_compra, venda_valor, venda_rota_completa, p_canal,
            p_viagem, p_passageiro, p_embarque, p_desembarque,
            p_funcionario, venda_id_desconto);

    INSERT INTO Pagamento (forma_pagamento, valor, data_hora, id_passagem)
    VALUES (p_forma, venda_valor, p_data_compra, LAST_INSERT_ID());

    SELECT 'Passagem vendida' AS mensagem, venda_valor AS valor;
END $$

DELIMITER ;

CALL sp_vender_passagem(3, 2, 1, 3, 10, 'INTERNET', NULL, 'CARTAO', '2026-12-08 10:00:00');

CALL sp_vender_passagem(1, 4, 1, 2, 2, 'GUICHE', 1, 'DINHEIRO', '2026-12-19 16:00:00');

SELECT p.poltrona, pa.nome, le.cidade AS embarque, ld.cidade AS desembarque, p.valor_final
FROM Passagem p
JOIN Passageiro pa ON pa.id_passageiro = p.id_passageiro
JOIN Local le ON le.id_local = p.id_local_embarque
JOIN Local ld ON ld.id_local = p.id_local_desembarque
WHERE p.id_viagem = 1
ORDER BY p.poltrona;

SELECT m.id_motorista, m.nome
FROM Motorista m
WHERE NOT EXISTS (
    SELECT * FROM EscalaMotorista e
    WHERE e.id_motorista = m.id_motorista
      AND e.data_hora_fim > '2026-12-21 10:00:00' - INTERVAL 12 HOUR
      AND e.data_hora_inicio < '2026-12-21 14:00:00' + INTERVAL 12 HOUR
);

SELECT * FROM vw_onibus_para_revisao;

SELECT canal_venda, COUNT(*) AS quantidade, SUM(valor_final) AS total
FROM Passagem
GROUP BY canal_venda;

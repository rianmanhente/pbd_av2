USE viacao_calango;

INSERT INTO TipoOnibus (id_tipo, nome, valor_km) VALUES
    (1, 'Leito',      0.45),
    (2, 'Semi-leito', 0.35),
    (3, 'Executivo',  0.30);

INSERT INTO Local (id_local, nome, cidade, uf, ponto_venda, parada_troca_motorista) VALUES
    (1, 'Rodoviária Novo Rio',          'Rio de Janeiro', 'RJ', TRUE,  FALSE),
    (2, 'Rodoviária de Resende',        'Resende',        'RJ', TRUE,  TRUE),
    (3, 'Terminal Tietê',               'São Paulo',      'SP', TRUE,  FALSE),
    (4, 'Rodoviária de Belo Horizonte', 'Belo Horizonte', 'MG', TRUE,  FALSE),
    (5, 'Rodoviária de Juiz de Fora',   'Juiz de Fora',   'MG', TRUE,  TRUE);

INSERT INTO Rota (id_rota, nome, desconto_rota_completa) VALUES
    (1, 'Rio de Janeiro - São Paulo',      15.00),
    (2, 'Rio de Janeiro - Belo Horizonte', 10.00);

INSERT INTO RotaParada (id_rota, id_local, ordem, km_desde_origem, minutos_desde_origem) VALUES
    (1, 1, 1,   0,   0),
    (1, 2, 2, 160, 150),
    (1, 3, 3, 430, 370),
    (2, 1, 1,   0,   0),
    (2, 5, 2, 185, 180),
    (2, 4, 3, 440, 450);

INSERT INTO DescontoAntecedencia (id_desconto, dias_minimos, percentual_desconto) VALUES
    (1,  7, 10.00),
    (2, 15, 15.00),
    (3, 30, 20.00);

INSERT INTO Motorista (id_motorista, nome, cpf, cnh) VALUES
    (1, 'Carlos Souza',   '11122233344', '00011122233'),
    (2, 'Ana Lima',       '22233344455', '00022233344'),
    (3, 'João Pereira',   '33344455566', '00033344455'),
    (4, 'Marcos Dias',    '44455566677', '00044455566'),
    (5, 'Paulo Reis',     '55566677788', '00055566677');

INSERT INTO Passageiro (id_passageiro, nome, cpf, email, telefone) VALUES
    (1, 'Maria Oliveira', '12345678901', 'maria@email.com',   '21988887777'),
    (2, 'Pedro Santos',   '23456789012', 'pedro@email.com',   '21977776666'),
    (3, 'Juliana Costa',  '34567890123', 'juliana@email.com', '11966665555'),
    (4, 'Lucas Ferreira', '45678901234', 'lucas@email.com',   '21955554444');

INSERT INTO Funcionario (id_funcionario, nome, matricula, id_local) VALUES
    (1, 'Roberto Alves',  'F001', 1),
    (2, 'Fernanda Rocha', 'F002', 3);

INSERT INTO Onibus (id_onibus, placa, capacidade, km_atual, km_ultima_revisao, id_tipo) VALUES
    (1, 'ABC1D23', 32,  85630.0,  80000.0, 3),
    (2, 'XYZ9K87', 28, 152300.0, 150000.0, 2),
    (3, 'LMN4P56', 23,  61000.0,  50000.0, 1);

INSERT INTO Revisao (id_revisao, data_revisao, km_revisao, observacao, id_onibus) VALUES
    (1, '2026-10-01',  80000.0, 'Troca de óleo e freios', 1),
    (2, '2026-11-15', 150000.0, 'Revisão completa',       2);

INSERT INTO Viagem (id_viagem, data_hora_partida, id_rota, id_onibus) VALUES
    (1, '2026-12-20 08:00:00', 1, 1),
    (2, '2026-12-20 22:00:00', 2, 3),
    (3, '2026-12-21 09:00:00', 1, 2);

INSERT INTO EscalaMotorista
    (id_escala, data_hora_inicio, data_hora_fim, km_percorrido, id_viagem, id_motorista, id_local_inicio, id_local_fim) VALUES
    (1, '2026-12-20 08:00:00', '2026-12-20 10:30:00', 160, 1, 1, 1, 2),
    (2, '2026-12-20 10:30:00', '2026-12-20 14:20:00', 270, 1, 2, 2, 3),
    (3, '2026-12-20 22:00:00', '2026-12-21 01:00:00', 185, 2, 3, 1, 5),
    (4, '2026-12-21 01:00:00', '2026-12-21 05:30:00', 255, 2, 4, 5, 4),
    (5, '2026-12-21 09:00:00', '2026-12-21 11:30:00', 160, 3, 1, 1, 2),
    (6, '2026-12-21 11:30:00', '2026-12-21 15:10:00', 270, 3, 2, 2, 3);

INSERT INTO Passagem
    (id_passagem, poltrona, data_compra, valor_final, rota_completa, canal_venda,
     id_viagem, id_passageiro, id_local_embarque, id_local_desembarque, id_funcionario, id_desconto) VALUES
    (1, 1, '2026-12-01 10:00:00',  93.20, TRUE,  'INTERNET', 1, 1, 1, 3, NULL, 2),
    (2, 3, '2026-12-19 15:00:00',  48.00, FALSE, 'GUICHE',   1, 2, 1, 2, 1,    NULL),
    (3, 2, '2026-12-10 20:00:00',  72.90, FALSE, 'INTERNET', 1, 3, 2, 3, NULL, 1),
    (4, 5, '2026-11-15 09:00:00', 142.56, TRUE,  'GUICHE',   2, 1, 1, 4, 1,    3);

INSERT INTO Pagamento (id_pagamento, forma_pagamento, valor, data_hora, id_passagem) VALUES
    (1, 'CARTAO',    93.20, '2026-12-01 10:01:00', 1),
    (2, 'DINHEIRO',  48.00, '2026-12-19 15:05:00', 2),
    (3, 'CARTAO',    72.90, '2026-12-10 20:02:00', 3),
    (4, 'DINHEIRO', 142.56, '2026-11-15 09:00:00', 4);

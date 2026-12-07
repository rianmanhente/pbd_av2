USE viacao_calango;

INSERT INTO TipoOnibus (id_tipo, nome, valor_km) VALUES (4, 'Convencional', 0.20);
UPDATE TipoOnibus SET valor_km = 0.22 WHERE id_tipo = 4;
SELECT * FROM TipoOnibus;
DELETE FROM TipoOnibus WHERE id_tipo = 4;

INSERT INTO Local (id_local, nome, cidade, uf, ponto_venda, parada_troca_motorista)
VALUES (6, 'Rodoviária de Volta Redonda', 'Volta Redonda', 'RJ', FALSE, FALSE);
UPDATE Local SET ponto_venda = TRUE WHERE id_local = 6;
SELECT * FROM Local;
DELETE FROM Local WHERE id_local = 6;

INSERT INTO Rota (id_rota, nome, desconto_rota_completa) VALUES (3, 'Rio de Janeiro - Vitória', 10.00);
UPDATE Rota SET desconto_rota_completa = 12.00 WHERE id_rota = 3;
SELECT * FROM Rota;
DELETE FROM Rota WHERE id_rota = 3;

INSERT INTO RotaParada (id_rota, id_local, ordem, km_desde_origem, minutos_desde_origem)
VALUES (1, 4, 4, 990, 900);
UPDATE RotaParada SET minutos_desde_origem = 910 WHERE id_rota = 1 AND id_local = 4;
SELECT * FROM RotaParada ORDER BY id_rota, ordem;
DELETE FROM RotaParada WHERE id_rota = 1 AND id_local = 4;

INSERT INTO DescontoAntecedencia (id_desconto, dias_minimos, percentual_desconto) VALUES (4, 60, 30.00);
UPDATE DescontoAntecedencia SET percentual_desconto = 25.00 WHERE id_desconto = 4;
SELECT * FROM DescontoAntecedencia;
DELETE FROM DescontoAntecedencia WHERE id_desconto = 4;

INSERT INTO Motorista (id_motorista, nome, cpf, cnh) VALUES (6, 'Rafael Gomes', '99988877766', '00099988877');
UPDATE Motorista SET nome = 'Rafael Gomes da Silva' WHERE id_motorista = 6;
SELECT * FROM Motorista;
DELETE FROM Motorista WHERE id_motorista = 6;

INSERT INTO Passageiro (id_passageiro, nome, cpf, email, telefone)
VALUES (5, 'Beatriz Nunes', '98765432100', NULL, '21944443333');
UPDATE Passageiro SET email = 'beatriz@email.com' WHERE id_passageiro = 5;
SELECT * FROM Passageiro;
DELETE FROM Passageiro WHERE id_passageiro = 5;

INSERT INTO Funcionario (id_funcionario, nome, matricula, id_local) VALUES (3, 'Camila Torres', 'F003', 1);
UPDATE Funcionario SET id_local = 4 WHERE id_funcionario = 3;
SELECT * FROM Funcionario;
DELETE FROM Funcionario WHERE id_funcionario = 3;

INSERT INTO Onibus (id_onibus, placa, capacidade, km_atual, km_ultima_revisao, id_tipo)
VALUES (4, 'QWE5R67', 32, 0, 0, 3);
UPDATE Onibus SET km_atual = 430 WHERE id_onibus = 4;
SELECT * FROM Onibus;
DELETE FROM Onibus WHERE id_onibus = 4;

INSERT INTO Revisao (id_revisao, data_revisao, km_revisao, observacao, id_onibus)
VALUES (3, '2026-12-05', 85630, 'Troca de óleo', 1);
UPDATE Revisao SET observacao = 'Troca de óleo e pneus' WHERE id_revisao = 3;
SELECT * FROM Revisao;
DELETE FROM Revisao WHERE id_revisao = 3;

INSERT INTO Viagem (id_viagem, data_hora_partida, id_rota, id_onibus) VALUES (4, '2026-12-31 23:00:00', 1, 2);
UPDATE Viagem SET data_hora_partida = '2026-12-31 22:00:00' WHERE id_viagem = 4;
SELECT * FROM Viagem;
DELETE FROM Viagem WHERE id_viagem = 4;

INSERT INTO EscalaMotorista (id_escala, data_hora_inicio, data_hora_fim, km_percorrido, id_viagem, id_motorista, id_local_inicio, id_local_fim)
VALUES (7, '2026-12-25 08:00:00', '2026-12-25 10:30:00', 160, 1, 5, 1, 2);
UPDATE EscalaMotorista SET data_hora_fim = '2026-12-25 10:45:00' WHERE id_escala = 7;
SELECT * FROM EscalaMotorista;
DELETE FROM EscalaMotorista WHERE id_escala = 7;

INSERT INTO Passagem (id_passagem, poltrona, data_compra, valor_final, rota_completa, canal_venda,
                      id_viagem, id_passageiro, id_local_embarque, id_local_desembarque, id_funcionario, id_desconto)
VALUES (5, 20, '2026-12-06 08:00:00', 48.00, FALSE, 'INTERNET', 1, 3, 1, 2, NULL, NULL);
UPDATE Passagem SET poltrona = 21 WHERE id_passagem = 5;
SELECT * FROM Passagem;

INSERT INTO Pagamento (id_pagamento, forma_pagamento, valor, data_hora, id_passagem)
VALUES (5, 'CARTAO', 48.00, '2026-12-06 08:00:00', 5);
UPDATE Pagamento SET data_hora = '2026-12-06 08:05:00' WHERE id_pagamento = 5;
SELECT * FROM Pagamento;

DELETE FROM Pagamento WHERE id_pagamento = 5;
DELETE FROM Passagem WHERE id_passagem = 5;

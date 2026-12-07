DROP DATABASE IF EXISTS viacao_calango;
CREATE DATABASE viacao_calango;
USE viacao_calango;

CREATE TABLE TipoOnibus (
    id_tipo INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(20) NOT NULL,
    valor_km DECIMAL(6,2) NOT NULL
);

CREATE TABLE Local (
    id_local INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    cidade VARCHAR(80) NOT NULL,
    uf CHAR(2) NOT NULL,
    ponto_venda BOOLEAN NOT NULL,
    parada_troca_motorista BOOLEAN NOT NULL
);

CREATE TABLE Rota (
    id_rota INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    desconto_rota_completa DECIMAL(5,2) NOT NULL
);

CREATE TABLE DescontoAntecedencia (
    id_desconto INT PRIMARY KEY AUTO_INCREMENT,
    dias_minimos INT NOT NULL,
    percentual_desconto DECIMAL(5,2) NOT NULL
);

CREATE TABLE Motorista (
    id_motorista INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    cnh CHAR(11) NOT NULL UNIQUE
);

CREATE TABLE Passageiro (
    id_passageiro INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    email VARCHAR(120),
    telefone VARCHAR(20)
);

CREATE TABLE Onibus (
    id_onibus INT PRIMARY KEY AUTO_INCREMENT,
    placa CHAR(7) NOT NULL UNIQUE,
    capacidade INT NOT NULL,
    km_atual DECIMAL(10,1) NOT NULL,
    km_ultima_revisao DECIMAL(10,1) NOT NULL,
    id_tipo INT NOT NULL,
    CHECK (capacidade IN (23, 28, 32)),
    FOREIGN KEY (id_tipo) REFERENCES TipoOnibus(id_tipo)
);

CREATE TABLE Revisao (
    id_revisao INT PRIMARY KEY AUTO_INCREMENT,
    data_revisao DATE NOT NULL,
    km_revisao DECIMAL(10,1) NOT NULL,
    observacao VARCHAR(255),
    id_onibus INT NOT NULL,
    FOREIGN KEY (id_onibus) REFERENCES Onibus(id_onibus)
);

CREATE TABLE Funcionario (
    id_funcionario INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    matricula VARCHAR(20) NOT NULL UNIQUE,
    id_local INT NOT NULL,
    FOREIGN KEY (id_local) REFERENCES Local(id_local)
);

CREATE TABLE RotaParada (
    id_rota INT NOT NULL,
    id_local INT NOT NULL,
    ordem INT NOT NULL,
    km_desde_origem DECIMAL(8,1) NOT NULL,
    minutos_desde_origem INT NOT NULL,
    PRIMARY KEY (id_rota, id_local),
    FOREIGN KEY (id_rota) REFERENCES Rota(id_rota),
    FOREIGN KEY (id_local) REFERENCES Local(id_local)
);

CREATE TABLE Viagem (
    id_viagem INT PRIMARY KEY AUTO_INCREMENT,
    data_hora_partida DATETIME NOT NULL,
    id_rota INT NOT NULL,
    id_onibus INT NOT NULL,
    FOREIGN KEY (id_rota) REFERENCES Rota(id_rota),
    FOREIGN KEY (id_onibus) REFERENCES Onibus(id_onibus)
);

CREATE TABLE EscalaMotorista (
    id_escala INT PRIMARY KEY AUTO_INCREMENT,
    data_hora_inicio DATETIME NOT NULL,
    data_hora_fim DATETIME NOT NULL,
    km_percorrido DECIMAL(6,1) NOT NULL,
    id_viagem INT NOT NULL,
    id_motorista INT NOT NULL,
    id_local_inicio INT NOT NULL,
    id_local_fim INT NOT NULL,
    CHECK (data_hora_fim <= data_hora_inicio + INTERVAL 6 HOUR),
    CHECK (km_percorrido <= 400),
    FOREIGN KEY (id_viagem) REFERENCES Viagem(id_viagem),
    FOREIGN KEY (id_motorista) REFERENCES Motorista(id_motorista),
    FOREIGN KEY (id_local_inicio) REFERENCES Local(id_local),
    FOREIGN KEY (id_local_fim) REFERENCES Local(id_local)
);

CREATE TABLE Passagem (
    id_passagem INT PRIMARY KEY AUTO_INCREMENT,
    poltrona INT NOT NULL,
    data_compra DATETIME NOT NULL,
    valor_final DECIMAL(10,2) NOT NULL,
    rota_completa BOOLEAN NOT NULL,
    canal_venda VARCHAR(10) NOT NULL,
    id_viagem INT NOT NULL,
    id_passageiro INT NOT NULL,
    id_local_embarque INT NOT NULL,
    id_local_desembarque INT NOT NULL,
    id_funcionario INT,
    id_desconto INT,
    CHECK (poltrona BETWEEN 1 AND 32),
    CHECK (canal_venda IN ('INTERNET', 'GUICHE')),
    FOREIGN KEY (id_viagem) REFERENCES Viagem(id_viagem),
    FOREIGN KEY (id_passageiro) REFERENCES Passageiro(id_passageiro),
    FOREIGN KEY (id_local_embarque) REFERENCES Local(id_local),
    FOREIGN KEY (id_local_desembarque) REFERENCES Local(id_local),
    FOREIGN KEY (id_funcionario) REFERENCES Funcionario(id_funcionario),
    FOREIGN KEY (id_desconto) REFERENCES DescontoAntecedencia(id_desconto)
);

CREATE TABLE Pagamento (
    id_pagamento INT PRIMARY KEY AUTO_INCREMENT,
    forma_pagamento VARCHAR(10) NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    data_hora DATETIME NOT NULL,
    id_passagem INT NOT NULL UNIQUE,
    CHECK (forma_pagamento IN ('CARTAO', 'DINHEIRO')),
    FOREIGN KEY (id_passagem) REFERENCES Passagem(id_passagem)
);

CREATE VIEW vw_onibus_para_revisao AS
SELECT id_onibus, placa, km_atual, km_ultima_revisao,
       km_atual - km_ultima_revisao AS km_sem_revisao
FROM Onibus
WHERE km_atual - km_ultima_revisao >= 10000;

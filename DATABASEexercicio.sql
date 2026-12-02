CREATE DATABASE bd_exercicio;
USE bd_exercicio;

CREATE TABLE departamento (
  codigo INT PRIMARY KEY,
  nome VARCHAR(50) NOT NULL,
  numero_funcionarios INT DEFAULT 0,
  cpf_gerente CHAR(11) UNIQUE
);

CREATE TABLE departamento_local (
  codigo_departamento INT,
  local VARCHAR(50),
  PRIMARY KEY (codigo_departamento, local),
  FOREIGN KEY (codigo_departamento) REFERENCES departamento (codigo)
);

CREATE TABLE funcionario (
  cpf CHAR(11) PRIMARY KEY,
  nome VARCHAR(50) NOT NULL,
  rua VARCHAR(50),
  numero VARCHAR(10),
  cep CHAR(8),
  salario DECIMAL(10,2),
  codigo_departamento INT,
  FOREIGN KEY (codigo_departamento) REFERENCES departamento (codigo)
);

-- o gerente se torna FK apos a tabela funcionarios ser criada 

ALTER TABLE departamento
    ADD FOREIGN KEY (cpf_gerente) REFERENCES funcionario (cpf);

CREATE TABLE projeto (
    numero INT PRIMARY KEY,
    nome VARCHAR (50) NOT NULL,
    local VARCHAR (50),
    codigo_departamento INT NOT NULL,
    FOREIGN KEY (codigo_departamento) REFERENCES departamento (codigo)
);

CREATE TABLE trabalha_no (
    cpf_funcionario CHAR (11),
    numero_projeto INT,
    PRIMARY KEY (cpf_funcionario, numero_projeto),
    FOREIGN KEY (cpf_funcionario) REFERENCES funcionario (cpf),
    FOREIGN KEY (numero_projeto) REFERENCES projeto (numero)
);

CREATE INDEX idx_funcionario_nome ON funcionario (nome);

INSERT INTO departamento (codigo, nome, numero_funcionarios) VALUES
  (1, 'Pesquisa', 2),
  (2, 'Administração', 2);

INSERT INTO departamento_local VALUES
  (1, 'São Paulo'),
  (1, 'Campinas'),
  (2, 'São Paulo');

INSERT INTO funcionario VALUES
  ('11111111111', 'Ana Souza',      'Rua das Flores', '100', '01001000', 8500.00, 1),
  ('22222222222', 'Bruno Lima',     'Av. Brasil',     '250', '01002000', 4200.00, 1),
  ('33333333333', 'Carla Mendes',   'Rua XV',         '45',  '01003000', 9100.00, 2),
  ('44444444444', 'Diego Ferreira', 'Rua do Sol',     '78',  '01004000', 3900.00, 2);

UPDATE departamento SET cpf_gerente = '11111111111' WHERE codigo = 1;
UPDATE departamento SET cpf_gerente = '33333333333' WHERE codigo = 2;

INSERT INTO projeto VALUES
  (10, 'ProdutoX',      'Campinas',  1),
  (20, 'Reorganização', 'São Paulo', 2);

INSERT INTO trabalha_no VALUES
  ('11111111111', 10),
  ('22222222222', 10),
  ('33333333333', 20),
  ('44444444444', 20);

--  consulta

SELECT f.nome, d.nome AS departamento, t.numero_projeto
FROM funcionario f
INNER JOIN departamento d ON d.codigo = f.codigo_departamento
INNER JOIN trabalha_no t ON t.cpf_funcionario = f.cpf;

-- trigger / e teste abaixo

CREATE TRIGGER trg_conta_funcionarios
AFTER INSERT ON funcionario
FOR EACH ROW
UPDATE departamento
SET numero_funcionarios = numero_funcionarios + 1
WHERE codigo = NEW.codigo_departamento;

INSERT INTO funcionario VALUES
  ('55555555555', 'Elisa Rocha', 'Rua Nova', '12', '01005000', 4500.00, 1);

  SELECT * FROM departamento;
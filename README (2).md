# bd_exercicio

Exercício de modelagem e SQL (MySQL) com um banco de dados de empresa: departamentos, funcionários, projetos e a alocação de funcionários em projetos.

O script `DATABASEexercicio.sql` cria o banco, as tabelas, insere dados de exemplo, executa uma consulta com `JOIN` e demonstra um trigger.

## Como executar

Requisitos: MySQL 8+ (ou MariaDB compatível).

```bash
mysql -u seu_usuario -p < DATABASEexercicio.sql
```

Ou abra o arquivo no MySQL Workbench / DBeaver e execute o script inteiro.

> O script começa com `CREATE DATABASE bd_exercicio;`. Se o banco já existir, remova-o antes (`DROP DATABASE bd_exercicio;`) ou o script falhará.

## Modelo de dados

| Tabela | Descrição | Chave primária |
|---|---|---|
| `departamento` | Departamentos da empresa, com contagem de funcionários e CPF do gerente | `codigo` |
| `departamento_local` | Locais onde cada departamento atua (um departamento pode ter vários) | `(codigo_departamento, local)` |
| `funcionario` | Dados pessoais, endereço, salário e departamento do funcionário | `cpf` |
| `projeto` | Projetos, cada um controlado por um departamento | `numero` |
| `trabalha_no` | Relação N:N entre funcionários e projetos | `(cpf_funcionario, numero_projeto)` |

### Relacionamentos

- `funcionario.codigo_departamento` → `departamento.codigo`
- `departamento.cpf_gerente` → `funcionario.cpf` (`UNIQUE`: um funcionário gerencia no máximo um departamento)
- `departamento_local.codigo_departamento` → `departamento.codigo`
- `projeto.codigo_departamento` → `departamento.codigo` (obrigatório)
- `trabalha_no.cpf_funcionario` → `funcionario.cpf`
- `trabalha_no.numero_projeto` → `projeto.numero`

### Dependência circular

`departamento` e `funcionario` referenciam uma à outra (o gerente é um funcionário, e o funcionário pertence a um departamento). Por isso a chave estrangeira `cpf_gerente` é adicionada com `ALTER TABLE` **depois** da criação de `funcionario`, e os gerentes são definidos com `UPDATE` após a inserção dos funcionários.

## Índice

- `idx_funcionario_nome`: índice em `funcionario(nome)` para acelerar buscas por nome.

## Dados de exemplo

**Departamentos:** Pesquisa (1) e Administração (2).

**Funcionários:** Ana Souza e Bruno Lima (Pesquisa); Carla Mendes e Diego Ferreira (Administração).

**Gerentes:** Ana Souza (Pesquisa) e Carla Mendes (Administração).

**Projetos:** ProdutoX (10, Campinas, Pesquisa) e Reorganização (20, São Paulo, Administração).

## Consulta de exemplo

Lista cada funcionário com seu departamento e o projeto em que trabalha:

```sql
SELECT f.nome, d.nome AS departamento, t.numero_projeto
FROM funcionario f
INNER JOIN departamento d ON d.codigo = f.codigo_departamento
INNER JOIN trabalha_no t ON t.cpf_funcionario = f.cpf;
```

## Trigger

`trg_conta_funcionarios` dispara após cada `INSERT` em `funcionario` e incrementa `numero_funcionarios` do departamento correspondente.

Teste incluído no script: a inserção de **Elisa Rocha** no departamento 1 faz o contador de Pesquisa passar de 2 para 3. Confira com:

```sql
SELECT * FROM departamento;
```

### Limitações

- O trigger cobre apenas `INSERT`. Remover um funcionário ou trocá-lo de departamento (`DELETE` / `UPDATE`) **não** atualiza o contador.
- Os valores iniciais de `numero_funcionarios` são digitados manualmente na carga inicial, sem relação com o trigger (que só é criado depois).

## Estrutura do repositório

```
.
├── DATABASEexercicio.sql   # script completo (DDL, carga, consulta e trigger)
└── README.md
```

# Plano Controle

Projeto Integrado — Sistema de gestão de serviços e finanças.

Sistema em modo texto/terminal, desenvolvido em **Dart** com banco de dados **MySQL**, utilizando conceitos de **Programação Orientada a Objetos (POO)**.

## O que o sistema faz

Organiza, em um só lugar e com dados persistidos, a rotina administrativa e financeira de quem presta serviços:

- Gerenciar serviços
- Gerenciar despesas
- Gerenciar pagamentos
- Gerenciar recebimentos
- Gerenciar documentos financeiros
- Gerenciar usuários
- Relatórios: financeiro, de serviços, de contas a pagar, de contas a receber e de documentos
- Testar a conexão com o banco de dados

## Dashboard — Power BI

![Dashboard do Plano Controle no Power BI](docs/dashboard.png)

A interface visual é no **Power BI**, conectado aos dados do sistema, com os painéis:

- Visão Geral
- Receitas e Serviços
- Compras e Despesas

> Os valores do painel são dados de teste do projeto.

## Interface

O sistema é operado pelo terminal, com login e menu principal com 12 opções.

A interface visual é no **Power BI**, conectado aos dados do sistema, com os painéis:

- Visão Geral
- Receitas e Serviços
- Compras e Despesas

## Tecnologias

- **Dart** — linguagem do projeto (SDK ^3.9.0)
- **MySQL** — banco de dados, via pacote `mysql1`
- **POO** — organização em camadas: modelos, repositórios e serviços
- **Power BI** — relatórios e visualização dos dados

## Estrutura

```
plano_controle_poo/plano_controle/
├── bin/main.dart            # ponto de entrada: login e menu principal
├── lib/
│   ├── database/            # conexão com o banco de dados
│   ├── models/              # servico, despesa, pagamento, recebimento, documento, usuario, relatorio
│   ├── repositories/        # acesso a dados (CRUD)
│   └── services/            # regras de negócio
├── documentos/
├── scripts/
├── test/
├── database/
│   └── Dump20261126.sql    # dump do banco de dados MySQL
├── power-bi/
│   └── Power_bi_projeto.pbix # painel do Power BI
└── RELATORIO_ANOTACOES.md # anotações do projeto
```

## Como rodar

Pré-requisitos: Dart SDK e MySQL.

1. Configure o banco de dados MySQL com o arquivo `Dump20261126.sql`.
2. Ajuste a conexão em `lib/database/`.
3. Instale as dependências:

```bash
dart pub get
```

4. Rode o sistema:

```bash
dart run
```

## Autor

José Luis Torres — Estudante de Ciência da Computação na UNIFEOB.

- LinkedIn: https://www.linkedin.com/in/josé-luis-torres-345aa3343
- GitHub: https://github.com/joswtorres0-hash

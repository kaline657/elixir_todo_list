
# Todo List — Elixir com Phoenix LiveView

**Discente:** Kaline Maria Carvalho  
**Instituição:** Universidade Federal do Maranhão (UFMA)  
**Disciplina:** Tópicos em Engenharia da Computação II  
**Professor:** Sérgio Costa

## Descrição

Aplicação web para gerenciamento de tarefas, desenvolvida com
Elixir e Phoenix LiveView, seguindo uma abordagem funcional
com atualização reativa da interface.

O projeto foi construído incrementalmente, desde a configuração
do Phoenix até a integração com banco de dados SQLite,
implementação do CRUD e personalização visual.

## Tecnologias utilizadas

- Elixir 1.20.5
- Erlang/OTP 29
- Phoenix Framework 1.8
- Phoenix LiveView
- Ecto
- SQLite
- Tailwind CSS v4
- daisyUI
- Git e GitHub

## Funcionalidades

- Cadastro de tarefas com validação do título
- Listagem de tarefas cadastradas
- Marcação de tarefas como concluídas
- Reabertura de tarefas concluídas
- Exclusão de tarefas
- Persistência de dados com SQLite
- Atualização da interface em tempo real
- Indicadores de tarefas totais, pendentes e concluídas

## Pré-requisitos

- Elixir 1.17 ou superior
- Erlang/OTP compatível
- Git

## Como executar

Clone o repositório:

```bash
git clone https://github.com/kaline657/elixir_todo_list.git
cd elixir_todo_list
```

Instale as dependências e prepare os recursos da aplicação:

```bash
mix setup
```

Crie o banco SQLite:

```bash
mix ecto.create
```

Execute as migrations:

```bash
mix ecto.migrate
```

Inicie o servidor:

```bash
mix phx.server
```

Acesse no navegador:

http://localhost:4000

## Estrutura principal

- `lib/elixir_todo_list_web/live/todo_live.ex` — interface e eventos LiveView
- `lib/elixir_todo_list/task.ex` — schema e validação das tarefas
- `lib/elixir_todo_list/repo.ex` — conexão com o banco SQLite
- `lib/elixir_todo_list/application.ex` — supervisão da aplicação
- `lib/elixir_todo_list_web/router.ex` — rotas
- `lib/elixir_todo_list_web/components/layouts.ex` — layout principal
- `priv/repo/migrations/` — estrutura de criação da tabela
- `assets/css/app.css` — configuração Tailwind e daisyUI

## Persistência dos dados

O banco de dados SQLite armazena as tarefas mesmo quando o
servidor é desligado. As migrations criam a tabela `tasks`,
com título, estado de conclusão e datas de registro.

Os arquivos locais do banco de dados não são enviados
ao GitHub, conforme as regras do `.gitignore`.

## Versionamento

O desenvolvimento foi registrado no GitHub em commits
correspondentes às fases do tutorial, permitindo acompanhar
a evolução da aplicação.

Repositório:
https://github.com/kaline657/elixir_todo_list

## Referência

Tutorial LambdaGEO — Elixir e Phoenix LiveView:

https://lambdageo-edu.github.io/lambdageo-tutorials/elixir/

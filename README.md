# poc10: API de Tarefas

API REST para gerenciar tarefas, com autenticação JWT. Cada usuário acessa apenas as próprias tarefas.

**Stack:** FastAPI, SQLAlchemy, MySQL 8.4 e Docker Compose.

## Como rodar

Pré-requisito: Docker com Docker Compose.

1. Clone o repositório e crie o `.env`:

   ```bash
   git clone https://github.com/DarioCampagnaCoutinho/poc10.git
   cd poc10
   cp .env.example .env
   ```

2. Edite o `.env`: troque as senhas e preencha `JWT_SECRET` com a saída de `openssl rand -hex 32`. A API não inicia sem um segredo de pelo menos 32 caracteres.

3. Suba os containers:

   ```bash
   docker compose up -d --build
   ```

A API fica em http://localhost:8010 e a documentação interativa em http://localhost:8010/docs. As tabelas são criadas automaticamente na inicialização.

Para parar, use `docker compose down`. Com `-v`, o comando também **apaga os dados do banco**.

## Variáveis de ambiente

| Variável | Descrição |
|---|---|
| `API_PORT` | Porta da API na sua máquina (padrão: 8010) |
| `MYSQL_DATABASE` | Nome do banco |
| `MYSQL_USER` / `MYSQL_PASSWORD` | Usuário e senha usados pela API |
| `MYSQL_ROOT_PASSWORD` | Senha do root do MySQL |
| `JWT_SECRET` | Segredo que assina os tokens (mínimo de 32 caracteres) |
| `JWT_EXPIRE_MINUTES` | Validade do token em minutos (padrão: 60) |

As credenciais do MySQL só são aplicadas na criação do volume. Mudá-las no `.env` depois disso não altera o banco existente.

## Endpoints

| Método | Rota | Token | Descrição |
|---|---|---|---|
| POST | `/users/register` | não | Cadastra um usuário (senha de 8 a 128 caracteres) |
| POST | `/users/login` | não | Devolve o token JWT |
| POST | `/users/logout` | sim | Invalida o token atual |
| GET | `/users/me` | sim | Dados do usuário logado |
| POST | `/tasks` | sim | Cria uma tarefa |
| GET | `/tasks` | sim | Lista as tarefas (`limit` de 1 a 100, padrão 50, e `offset`) |
| GET | `/tasks/{id}` | sim | Consulta uma tarefa |
| PATCH | `/tasks/{id}` | sim | Altera `title` e/ou `description` |
| DELETE | `/tasks/{id}` | sim | Remove uma tarefa |

Os campos `data` (criação) e `data_update` (última alteração) são preenchidos automaticamente, em UTC.

## Exemplo de uso

```bash
# Cadastro
curl -X POST http://localhost:8010/users/register \
  -H "Content-Type: application/json" \
  -d '{"name": "Ana", "email": "ana@example.com", "password": "senha-segura"}'

# Login: é um formulário, com o e-mail no campo "username"
curl -X POST http://localhost:8010/users/login \
  -d "username=ana@example.com" -d "password=senha-segura"

# Use o access_token devolvido pelo login
TOKEN="cole-o-token-aqui"

curl -X POST http://localhost:8010/tasks \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title": "Estudar", "description": "FastAPI"}'

curl http://localhost:8010/tasks -H "Authorization: Bearer $TOKEN"
```

## Testes

Os testes são de ponta a ponta: exigem a API no ar e gravam usuários e tarefas de teste no banco.

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements-dev.txt
.venv/bin/python -m pytest
```

Se a API estiver em outro endereço, defina `API_URL`, por exemplo `API_URL=http://localhost:8000`.

## Estrutura

```
app/
  main.py        # aplicação e criação das tabelas
  config.py      # variáveis de ambiente
  database.py    # conexão com o MySQL
  models.py      # tabelas users, tasks e revoked_tokens
  schemas.py     # validação de entrada e saída
  security.py    # senhas, JWT e usuário logado
  routers/       # rotas de users e tasks
tests/           # testes de ponta a ponta
```

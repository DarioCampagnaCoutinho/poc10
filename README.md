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

## Deploy no Kubernetes

A infraestrutura fica em [`terraform/`](terraform/README.md). Os manifests ficam em `k8s/` (namespace, ConfigMap, Deployment, Service e Ingress) e são aplicados pela pipeline [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml). A cada push na `main` que muda a aplicação ou os manifests, ela:

1. roda os testes contra um MySQL temporário;
2. publica a imagem em `ghcr.io/dariocampagnacoutinho/poc10`, com a tag do commit;
3. cria os secrets no cluster, instala ou atualiza o NGINX Ingress Controller e aplica os manifests, esperando o rollout terminar.

Também dá para rodar manualmente em *Actions → deploy → Run workflow*.

### Configuração (uma vez)

1. **Secrets do GitHub:** em *Settings → Secrets and variables → Actions*, crie os secrets abaixo. Os valores do banco vêm do Terraform, rodando em `terraform/`.

   | Secret | Valor |
   |---|---|
   | `DIGITALOCEAN_TOKEN` | Token de API com acesso de leitura ao Kubernetes |
   | `MYSQL_HOST` | `terraform output -raw database_host` |
   | `MYSQL_PASSWORD` | `terraform output -raw database_password` |
   | `MYSQL_CA_CERT` | `terraform output -raw database_ca_certificate` |
   | `JWT_SECRET` | `openssl rand -hex 32` |

   Com o GitHub CLI logado, dá para enviar sem exibir os valores, por exemplo: `terraform output -raw database_password | gh secret set MYSQL_PASSWORD`.

2. **Porta do banco:** confira se `terraform output database_port` é `25060`, o valor em `k8s/configmap.yaml`.

3. **Imagem:** o pacote `poc10` no GitHub precisa ser público para o cluster baixá-lo. No primeiro deploy, ele herdou a visibilidade do repositório. Se o deploy falhar com `ImagePullBackOff`, confira em *seu perfil → Packages → poc10 → Package settings*.

Trocar um secret no GitHub só vale no cluster depois de rodar a pipeline de novo.

### Acessar a API no cluster

A API é exposta por um Ingress (`k8s/ingress.yaml`), atendido pelo [NGINX Ingress Controller](https://github.com/nginx/kubernetes-ingress) da F5/NGINX. A pipeline instala o controller com Helm, usando os valores de `k8s/ingress-controller/values.yaml`. Ele roda na rede do próprio nó (`hostNetwork`) e responde na porta 80 do IP público, sem load balancer (US$ 12/mês) e sem domínio. Um firewall criado pelo Terraform libera a porta 80 só para os IPs em `api_allowed_cidrs`. Defina-os em `terraform/terraform.tfvars`, que fica fora do Git:

```hcl
api_allowed_cidrs = ["SEU-IP/32"] # descubra com: curl https://api.ipify.org
```

Depois de rodar `plan` e `apply` em `terraform/`, descubra o IP do nó e acesse:

```bash
KUBECONFIG=~/.kube/poc10.yaml kubectl get nodes -o wide   # coluna EXTERNAL-IP
curl http://EXTERNAL-IP/health
```

A documentação interativa fica em `http://EXTERNAL-IP/docs`. O IP do nó muda quando ele é recriado, por exemplo numa atualização do Kubernetes. Se a sua internet trocar de IP, atualize o `terraform.tfvars` e rode `plan` e `apply` de novo. A API responde só em HTTP: HTTPS exige um domínio.

Sem nenhum IP liberado, ainda dá para acessar por túnel: `kubectl -n poc10 port-forward svc/tasks-api 8080:80`.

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
k8s/             # manifests do Kubernetes
terraform/       # infraestrutura na DigitalOcean
.github/         # pipeline de deploy
```

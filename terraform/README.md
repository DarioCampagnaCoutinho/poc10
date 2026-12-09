# Infraestrutura (DigitalOcean)

| Recurso | Configuração | Custo aproximado |
|---|---|---|
| VPC | rede privada `192.168.32.0/20` do cluster e do banco | sem custo |
| Kubernetes (DOKS) | 1 nó `s-1vcpu-2gb`, sem HA | US$ 12/mês |
| MySQL gerenciado | 1 nó `db-s-1vcpu-1gb`, acessível só pelo cluster | US$ 15/mês |
| Spaces (S3) | bucket privado e versionado, guarda o state | US$ 5/mês |

Total de cerca de **US$ 32/mês**, com preços consultados em dezembro de 2026. Load balancers e volumes criados pelo Kubernetes são cobrados à parte.

```
terraform/
  bootstrap/     # cria o bucket do state (state local)
  main.tf        # cria a VPC, o cluster e o banco (state no bucket)
  modules/       # storage, network, kubernetes e database
  tests/         # testes com provider simulado
```

## Testar sem criar nada

Não precisa de credenciais. Rode em `terraform/` e em `terraform/bootstrap/`:

```bash
terraform init -backend=false
terraform validate
terraform test
```

## Subir

Crie no painel da DigitalOcean um token de API e uma chave do Spaces com permissão para criar buckets. Depois exporte:

```bash
export DIGITALOCEAN_TOKEN="..."
export SPACES_ACCESS_KEY_ID="..."
export SPACES_SECRET_ACCESS_KEY="..."
# O backend S3 lê a mesma chave do Spaces por estes nomes
export AWS_ACCESS_KEY_ID="$SPACES_ACCESS_KEY_ID"
export AWS_SECRET_ACCESS_KEY="$SPACES_SECRET_ACCESS_KEY"
```

1. Crie o bucket, com um nome único, e gere o `backend.hcl`:

   ```bash
   cd terraform/bootstrap
   terraform init
   terraform apply -var bucket_name=ESCOLHA-UM-NOME
   terraform output -raw backend_config > ../backend.hcl
   ```

2. Crie a VPC, o cluster e o banco:

   ```bash
   cd ..
   terraform init -reconfigure -backend-config=backend.hcl
   terraform plan -out=infra.tfplan
   terraform apply infra.tfplan
   ```

3. Acesse o cluster:

   ```bash
   (umask 077; terraform output -raw kubeconfig > ~/.kube/poc10.yaml)
   KUBECONFIG=~/.kube/poc10.yaml kubectl get nodes
   ```

O state contém a senha do banco e o kubeconfig: não o versione nem torne o bucket público. Guarde também o `bootstrap/terraform.tfstate`, que existe só na sua máquina.

## Destruir

Antes, remova do cluster os Services do tipo LoadBalancer e os volumes, que podem continuar sendo cobrados. Depois, em `terraform/`:

```bash
terraform destroy
```

Isso **apaga o banco e os dados**. O bucket do state permanece, e a assinatura do Spaces continua sendo cobrada.

# Provider simulado: não usa credenciais nem cria nada na DigitalOcean.
mock_provider "digitalocean" {
  mock_data "digitalocean_kubernetes_versions" {
    defaults = {
      latest_version = "1.37.0-do.0"
    }
  }

  mock_resource "digitalocean_kubernetes_cluster" {
    defaults = {
      kube_config = [{ raw_config = "kubeconfig-simulado" }]
    }
  }
}

run "custo_minimo" {
  assert {
    condition     = module.kubernetes.ha == false
    error_message = "O control plane não pode ter HA (US$ 40/mês)."
  }

  assert {
    condition     = module.kubernetes.node_pool == { size = "s-1vcpu-2gb", node_count = 1 }
    error_message = "O cluster deve ter um único nó do menor plano."
  }

  assert {
    condition     = module.database.size == "db-s-1vcpu-1gb" && module.database.node_count == 1
    error_message = "O MySQL deve usar o menor plano, com um único nó."
  }
}

run "banco_restrito_ao_cluster" {
  assert {
    condition     = jsonencode(module.database.firewall_rules) == jsonencode([{ type = "k8s", value = module.kubernetes.id }])
    error_message = "Só o cluster Kubernetes pode acessar o banco."
  }
}

run "mesma_vpc" {
  assert {
    condition     = module.kubernetes.vpc_id == module.network.id && module.database.vpc_id == module.network.id
    error_message = "O cluster e o banco devem usar a VPC do projeto."
  }
}

run "api_fechada_sem_ips" {
  variables {
    api_allowed_cidrs = []
  }

  assert {
    condition     = length(module.kubernetes.api_firewall) == 0
    error_message = "Sem IPs informados, nenhuma porta da API deve ser liberada."
  }
}

run "api_liberada_so_para_ips_informados" {
  variables {
    api_allowed_cidrs = ["203.0.113.10/32"]
  }

  assert {
    condition = jsonencode(module.kubernetes.api_firewall) == jsonencode([{
      tags  = ["k8s:${module.kubernetes.id}"]
      rules = [{ port = "30080", sources = ["203.0.113.10/32"] }]
    }])
    error_message = "O firewall deve liberar só a porta 30080, só para os IPs informados, nos nós do cluster."
  }
}

run "rejeita_ip_invalido" {
  command = plan

  variables {
    api_allowed_cidrs = ["meu-ip"]
  }

  expect_failures = [var.api_allowed_cidrs]
}

mock_provider "digitalocean" {}

run "gera_config_do_backend" {
  variables {
    bucket_name = "poc10-tfstate-teste"
  }

  assert {
    condition     = strcontains(output.backend_config, "bucket    = \"poc10-tfstate-teste\"")
    error_message = "O backend deve apontar para o bucket criado."
  }

  assert {
    condition     = strcontains(output.backend_config, "https://nyc3.digitaloceanspaces.com")
    error_message = "O endpoint deve usar a região do bucket."
  }
}

run "rejeita_nome_invalido" {
  command = plan

  variables {
    bucket_name = "Nome_Invalido"
  }

  expect_failures = [var.bucket_name]
}

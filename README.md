# GCP Observability Stack

Sistema completo de observabilidade para Google Cloud Platform utilizando Cloud Monitoring, Cloud Logging e Cloud Trace. Este projeto demonstra como implementar um stack de observabilidade production-ready no GCP.

## Objetivo

Este projeto fornece uma solução completa de observabilidade que inclui:
- Configuração de métricas customizadas no Cloud Monitoring
- Dashboards pré-configurados para visualização
- Alertas configuráveis baseados em SLOs
- Análise de logs com Cloud Logging e exportação para BigQuery
- Rastreamento distribuído com Cloud Trace
- Instrumentação de aplicações para coleta de métricas

## Arquitetura

O projeto utiliza os seguintes serviços do GCP:
- Cloud Monitoring: Métricas, dashboards e alertas
- Cloud Logging: Coleta, análise e exportação de logs
- Cloud Trace: Rastreamento distribuído de requisições
- BigQuery: Armazenamento e análise de logs exportados
- Cloud Functions: Processamento de métricas customizadas
- Cloud Run: Aplicação de exemplo instrumentada

## Pré-requisitos

- Conta Google Cloud Platform ativa com billing habilitado
- Google Cloud SDK (gcloud) instalado e configurado
- Terraform >= 1.0 instalado
- Python 3.8 ou superior
- Permissões necessárias no GCP:
  - Monitoring Admin
  - Logging Admin
  - BigQuery Admin
  - Service Usage Admin
  - Cloud Functions Admin

## Instalação

1. Clone o repositório:
```bash
git clone https://github.com/thomvendramel-collab/gcp-observability-stack.git
cd gcp-observability-stack
```

2. Configure as variáveis do Terraform:
```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
```

Edite `terraform.tfvars` com seus valores:
```hcl
project_id    = "seu-project-id"
region        = "us-central1"
environment   = "production"
alert_email   = "seu-email@exemplo.com"
log_filter    = "severity>=ERROR"
```

3. Inicialize e aplique o Terraform:
```bash
terraform init
terraform plan
terraform apply
```

4. Execute o script de configuração:
```bash
cd ../scripts
chmod +x setup.sh
./setup.sh
```

5. Crie métricas customizadas (opcional):
```bash
python3 create-custom-metrics.py
```

## Componentes

### Cloud Monitoring

O projeto configura:
- Dashboards para visualização de métricas de sistema e aplicação
- Alertas baseados em thresholds configuráveis
- Uptime checks para monitoramento de disponibilidade
- Métricas customizadas via API

### Cloud Logging

Configuração inclui:
- Log sinks para exportação de logs críticos
- Queries pré-definidas para troubleshooting comum
- Exportação automática para BigQuery para análise histórica
- Filtros de logs por severidade e tipo

### Cloud Trace

Instrumentação para:
- Rastreamento de requisições HTTP
- Análise de performance de endpoints
- Identificação de gargalos em aplicações distribuídas

## Estrutura do Projeto

```
gcp-observability-stack/
├── README.md
├── LICENSE
├── .gitignore
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── monitoring.tf
├── scripts/
│   ├── setup.sh
│   ├── create-custom-metrics.py
│   └── export-logs-to-bigquery.sh
├── dashboards/
│   └── monitoring-dashboard.json
├── examples/
│   └── sample-app/
│       ├── main.py
│       ├── requirements.txt
│       └── Dockerfile
└── docs/
    └── architecture.md
```

## Uso

### Visualizar Dashboards

Acesse o Cloud Console:
```
https://console.cloud.google.com/monitoring/dashboards
```

### Consultar Logs

Use o Cloud Logging Explorer ou execute queries via gcloud:
```bash
gcloud logging read "resource.type=cloud_run_revision AND severity>=ERROR" --limit 50
```

### Analisar Logs no BigQuery

Após a exportação, consulte os logs no BigQuery:
```sql
SELECT 
  timestamp,
  severity,
  jsonPayload.message
FROM `seu-project.monitoring_logs.cloud_logs_export`
WHERE severity = "ERROR"
ORDER BY timestamp DESC
LIMIT 100
```

## Customização

### Adicionar Métricas Customizadas

Edite `scripts/create-custom-metrics.py` e adicione suas métricas:
```python
create_custom_metric(
    project_id,
    "Sua Métrica",
    "custom/your_metric_name"
)
```

### Configurar Alertas Adicionais

Edite `terraform/monitoring.tf` para adicionar novas alert policies.

## Troubleshooting

### Erro de permissões
Verifique se a service account tem as permissões necessárias:
```bash
gcloud projects get-iam-policy seu-project-id
```

### Logs não aparecem no BigQuery
Verifique se o log sink está ativo:
```bash
gcloud logging sinks list
```

## Documentação Adicional

Consulte `docs/architecture.md` para detalhes da arquitetura e decisões de design.

## Contribuindo

Contribuições são bem-vindas. Por favor:
1. Faça fork do projeto
2. Crie uma branch para sua feature
3. Commit suas mudanças
4. Abra um Pull Request

## Licença

MIT License - veja o arquivo LICENSE para detalhes.

## Autor

Criado como exemplo de implementação de observabilidade no GCP para fins educacionais e de referência.


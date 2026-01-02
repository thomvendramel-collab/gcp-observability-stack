# Arquitetura do GCP Observability Stack

## Visão Geral

Este documento descreve a arquitetura e decisões de design do sistema de observabilidade implementado no Google Cloud Platform.

## Componentes Principais

### Cloud Monitoring

O Cloud Monitoring é o componente central para coleta e visualização de métricas:

- **Métricas do Sistema**: Coletadas automaticamente para recursos GCP (Compute Engine, Cloud Run, GKE, etc.)
- **Métricas Customizadas**: Criadas via API para monitorar aspectos específicos da aplicação
- **Dashboards**: Visualizações pré-configuradas para análise de métricas
- **Alertas**: Políticas de alerta baseadas em thresholds e condições configuráveis
- **SLOs**: Service Level Objectives para medir disponibilidade e performance

### Cloud Logging

Sistema de coleta e análise de logs:

- **Coleta Automática**: Logs de todos os serviços GCP são coletados automaticamente
- **Filtros**: Filtros configuráveis para exportar apenas logs relevantes
- **Exportação para BigQuery**: Logs críticos são exportados para análise histórica
- **Queries**: Linguagem de consulta poderosa para busca e análise de logs

### Cloud Trace

Rastreamento distribuído de requisições:

- **Instrumentação**: Integração com aplicações para rastrear requisições
- **Análise de Performance**: Identificação de gargalos e latência
- **Visualização**: Interface para visualizar traces de requisições distribuídas

### BigQuery

Armazenamento e análise de logs:

- **Dataset Dedicado**: Dataset específico para logs exportados
- **Retenção Configurável**: Período de retenção configurável (padrão: 90 dias)
- **Análise SQL**: Queries SQL para análise complexa de logs

## Fluxo de Dados

```
Aplicação
    |
    | (métricas customizadas)
    v
Cloud Monitoring API
    |
    | (coleta automática)
    v
Cloud Monitoring
    |
    | (alertas)
    v
Notification Channels (Email)
```

```
Aplicação/Serviços GCP
    |
    | (logs)
    v
Cloud Logging
    |
    | (filtro: severity>=ERROR)
    v
Log Sink
    |
    | (exportação)
    v
BigQuery Dataset
```

## Decisões de Design

### Por que Cloud Monitoring ao invés de Prometheus?

- Integração nativa com serviços GCP
- Escalabilidade automática
- Sem necessidade de gerenciar infraestrutura
- SLOs e alertas avançados integrados

### Por que exportar logs para BigQuery?

- Análise histórica de longo prazo
- Queries SQL complexas
- Integração com outras ferramentas de análise
- Custo-efetivo para grandes volumes

### Estrutura de Alertas

Os alertas são configurados com:
- **Thresholds configuráveis**: Valores ajustáveis por ambiente
- **Duração mínima**: Evita alertas de curta duração (noise)
- **Rate limiting**: Previne spam de notificações
- **Auto-close**: Fecha alertas automaticamente após resolução

## Segurança

- **IAM**: Permissões mínimas necessárias para cada componente
- **Service Accounts**: Uso de service accounts dedicadas quando possível
- **Logs Sensíveis**: Filtros para evitar exportar dados sensíveis

## Custos

Estimativa de custos (varia por uso):
- Cloud Monitoring: Primeiros 150MB de métricas grátis, depois $0.258/100MB
- Cloud Logging: Primeiros 50GB de logs grátis, depois $0.50/GB
- BigQuery: Armazenamento $0.02/GB/mês, queries $5/TB processado

## Melhores Práticas Implementadas

1. **Separação de ambientes**: Variáveis diferentes para dev/staging/prod
2. **Infraestrutura como Código**: Tudo versionado no Terraform
3. **Documentação**: README e arquitetura documentados
4. **Exemplos práticos**: Aplicação de exemplo incluída
5. **Scripts automatizados**: Setup e configuração automatizados

## Próximos Passos

Melhorias futuras possíveis:
- Integração com PagerDuty para alertas críticos
- Dashboards customizados adicionais
- Métricas de negócio (business metrics)
- Integração com CI/CD para métricas de deploy
- Análise de custos e otimização


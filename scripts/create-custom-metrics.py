#!/usr/bin/env python3
"""
Script para criar métricas customizadas no Cloud Monitoring

Este script demonstra como criar métricas customizadas via API do Cloud Monitoring.
As métricas podem ser usadas para monitorar aspectos específicos da aplicação.
"""

import os
import sys
from google.cloud import monitoring_v3
from google.cloud.monitoring_v3 import MetricDescriptor
from google.api_core import exceptions


def create_custom_metric(project_id, metric_name, metric_type, description, unit="1"):
    """
    Cria uma métrica customizada no Cloud Monitoring
    
    Args:
        project_id: ID do projeto GCP
        metric_name: Nome amigável da métrica
        metric_type: Tipo da métrica (ex: custom.googleapis.com/queue/processing_time)
        description: Descrição da métrica
        unit: Unidade da métrica (padrão: "1" para contador)
    
    Returns:
        MetricDescriptor criado
    """
    client = monitoring_v3.MetricServiceClient()
    project_name = f"projects/{project_id}"
    
    descriptor = MetricDescriptor()
    descriptor.type = f"custom.googleapis.com/{metric_type}"
    descriptor.metric_kind = MetricDescriptor.MetricKind.GAUGE
    descriptor.value_type = MetricDescriptor.ValueType.DOUBLE
    descriptor.description = description
    descriptor.display_name = metric_name
    descriptor.unit = unit
    
    try:
        descriptor = client.create_metric_descriptor(
            name=project_name, metric_descriptor=descriptor
        )
        print(f"✓ Métrica criada: {descriptor.name}")
        return descriptor
    except exceptions.AlreadyExists:
        print(f"⚠ Métrica já existe: {descriptor.type}")
        return None
    except Exception as e:
        print(f"✗ Erro ao criar métrica {metric_type}: {e}")
        return None


def main():
    """Função principal"""
    project_id = os.environ.get("GOOGLE_CLOUD_PROJECT")
    if not project_id:
        # Tentar obter do gcloud
        import subprocess
        try:
            result = subprocess.run(
                ["gcloud", "config", "get-value", "project"],
                capture_output=True,
                text=True,
                check=True
            )
            project_id = result.stdout.strip()
        except (subprocess.CalledProcessError, FileNotFoundError):
            print("Erro: GOOGLE_CLOUD_PROJECT não configurado e gcloud não disponível")
            print("Configure a variável de ambiente GOOGLE_CLOUD_PROJECT ou use: gcloud config set project SEU-PROJECT-ID")
            sys.exit(1)
    
    if not project_id:
        print("Erro: Não foi possível determinar o project ID")
        sys.exit(1)
    
    print(f"Criando métricas customizadas no projeto: {project_id}")
    print("")
    
    # Exemplos de métricas customizadas
    metrics = [
        {
            "name": "Queue Processing Time",
            "type": "queue/processing_time",
            "description": "Tempo médio de processamento de itens na fila (em segundos)",
            "unit": "s"
        },
        {
            "name": "Active Connections",
            "type": "connections/active",
            "description": "Número de conexões ativas no sistema",
            "unit": "1"
        },
        {
            "name": "Cache Hit Rate",
            "type": "cache/hit_rate",
            "description": "Taxa de acerto do cache (0-1)",
            "unit": "1"
        },
        {
            "name": "Database Query Duration",
            "type": "database/query_duration",
            "description": "Duração de queries no banco de dados (em milissegundos)",
            "unit": "ms"
        }
    ]
    
    created_count = 0
    for metric in metrics:
        result = create_custom_metric(
            project_id,
            metric["name"],
            metric["type"],
            metric["description"],
            metric["unit"]
        )
        if result:
            created_count += 1
    
    print("")
    print(f"Total: {created_count} métricas criadas/verificadas")
    print("")
    print("Para usar essas métricas, envie dados via Cloud Monitoring API:")
    print("https://cloud.google.com/monitoring/custom-metrics/creating-metrics")


if __name__ == "__main__":
    main()


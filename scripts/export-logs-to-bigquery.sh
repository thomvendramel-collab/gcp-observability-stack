#!/bin/bash

# Script para exportar logs do Cloud Logging para BigQuery
# Este script cria queries úteis para análise de logs exportados

set -e

PROJECT_ID=$(gcloud config get-value project 2>/dev/null)

if [ -z "$PROJECT_ID" ]; then
    echo "Erro: Nenhum projeto configurado"
    exit 1
fi

DATASET_ID="monitoring_logs"
TABLE_ID="cloud_logs_export"

echo "=== Exportação de Logs para BigQuery ==="
echo "Projeto: ${PROJECT_ID}"
echo "Dataset: ${DATASET_ID}"
echo ""

# Verificar se o dataset existe
if ! bq ls -d "${PROJECT_ID}:${DATASET_ID}" &> /dev/null; then
    echo "Dataset não encontrado. Certifique-se de que o Terraform foi aplicado."
    exit 1
fi

echo "Queries úteis para análise de logs:"
echo ""
echo "1. Erros nas últimas 24 horas:"
echo "SELECT"
echo "  timestamp,"
echo "  severity,"
echo "  resource.type,"
echo "  jsonPayload.message"
echo "FROM \`${PROJECT_ID}.${DATASET_ID}.${TABLE_ID}\`"
echo "WHERE severity = 'ERROR'"
echo "  AND timestamp >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 24 HOUR)"
echo "ORDER BY timestamp DESC"
echo "LIMIT 100;"
echo ""
echo "2. Contagem de erros por tipo de recurso:"
echo "SELECT"
echo "  resource.type,"
echo "  COUNT(*) as error_count"
echo "FROM \`${PROJECT_ID}.${DATASET_ID}.${TABLE_ID}\`"
echo "WHERE severity = 'ERROR'"
echo "  AND timestamp >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 7 DAY)"
echo "GROUP BY resource.type"
echo "ORDER BY error_count DESC;"
echo ""
echo "3. Logs por nível de severidade:"
echo "SELECT"
echo "  severity,"
echo "  COUNT(*) as count"
echo "FROM \`${PROJECT_ID}.${DATASET_ID}.${TABLE_ID}\`"
echo "WHERE timestamp >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 24 HOUR)"
echo "GROUP BY severity"
echo "ORDER BY count DESC;"
echo ""

echo "Para executar essas queries, use:"
echo "bq query --use_legacy_sql=false 'SUA_QUERY_AQUI'"


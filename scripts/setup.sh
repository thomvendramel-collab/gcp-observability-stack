#!/bin/bash

# Script de configuração inicial do Observability Stack
# Este script valida pré-requisitos e configura o ambiente

set -e

echo "=== GCP Observability Stack - Setup ==="
echo ""

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Função para verificar se comando existe
check_command() {
    if ! command -v $1 &> /dev/null; then
        echo -e "${RED}Erro: $1 não está instalado${NC}"
        exit 1
    fi
}

# Verificar pré-requisitos
echo "Verificando pré-requisitos..."
check_command gcloud
check_command terraform
check_command python3

echo -e "${GREEN}Pré-requisitos OK${NC}"
echo ""

# Verificar autenticação GCP
echo "Verificando autenticação GCP..."
if ! gcloud auth list --filter=status:ACTIVE --format="value(account)" | grep -q .; then
    echo -e "${YELLOW}Aviso: Nenhuma conta ativa encontrada. Execute: gcloud auth login${NC}"
    exit 1
fi

ACTIVE_ACCOUNT=$(gcloud auth list --filter=status:ACTIVE --format="value(account)" | head -n1)
echo -e "${GREEN}Conta ativa: ${ACTIVE_ACCOUNT}${NC}"
echo ""

# Verificar projeto configurado
echo "Verificando projeto GCP..."
PROJECT_ID=$(gcloud config get-value project 2>/dev/null)
if [ -z "$PROJECT_ID" ]; then
    echo -e "${RED}Erro: Nenhum projeto configurado. Execute: gcloud config set project SEU-PROJECT-ID${NC}"
    exit 1
fi

echo -e "${GREEN}Projeto: ${PROJECT_ID}${NC}"
echo ""

# Verificar APIs habilitadas
echo "Verificando APIs necessárias..."
APIS=(
    "monitoring.googleapis.com"
    "logging.googleapis.com"
    "bigquery.googleapis.com"
    "cloudtrace.googleapis.com"
)

for api in "${APIS[@]}"; do
    if gcloud services list --enabled --filter="name:${api}" --format="value(name)" | grep -q "${api}"; then
        echo -e "${GREEN}API ${api} está habilitada${NC}"
    else
        echo -e "${YELLOW}Habilitando API ${api}...${NC}"
        gcloud services enable "${api}" --project="${PROJECT_ID}"
    fi
done

echo ""
echo -e "${GREEN}=== Setup concluído com sucesso ===${NC}"
echo ""
echo "Próximos passos:"
echo "1. Configure terraform.tfvars com seus valores"
echo "2. Execute: cd terraform && terraform init && terraform apply"
echo "3. (Opcional) Execute: python3 scripts/create-custom-metrics.py"


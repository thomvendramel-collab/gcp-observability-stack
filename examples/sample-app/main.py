"""
Aplicação de exemplo instrumentada para Cloud Monitoring e Cloud Trace

Esta aplicação demonstra como instrumentar uma aplicação Python para
coletar métricas customizadas e traces distribuídos.
"""

import os
import time
import logging
from flask import Flask, request, jsonify
from google.cloud import monitoring_v3
from google.cloud import trace_v1
from google.cloud.trace_v1 import trace_service

# Configurar logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = Flask(__name__)

# Configurações
PROJECT_ID = os.environ.get("GOOGLE_CLOUD_PROJECT", "seu-project-id")
SERVICE_NAME = os.environ.get("SERVICE_NAME", "sample-app")

# Cliente do Cloud Monitoring
monitoring_client = monitoring_v3.MetricServiceClient()
project_name = f"projects/{PROJECT_ID}"

# Cliente do Cloud Trace
trace_client = trace_service.TraceServiceClient()


def write_metric(metric_type, value, labels=None):
    """
    Escreve uma métrica customizada no Cloud Monitoring
    
    Args:
        metric_type: Tipo da métrica (ex: queue/processing_time)
        value: Valor da métrica
        labels: Dicionário com labels opcionais
    """
    try:
        series = monitoring_v3.TimeSeries()
        series.metric.type = f"custom.googleapis.com/{metric_type}"
        series.resource.type = "global"
        
        if labels:
            series.metric.labels.update(labels)
        
        now = time.time()
        seconds = int(now)
        nanos = int((now - seconds) * 10**9)
        
        interval = monitoring_v3.TimeInterval(
            {
                "end_time": {"seconds": seconds, "nanos": nanos},
                "start_time": {"seconds": seconds - 60, "nanos": nanos},
            }
        )
        
        point = monitoring_v3.Point(
            {
                "interval": interval,
                "value": {"double_value": value},
            }
        )
        
        series.points = [point]
        
        monitoring_client.create_time_series(
            name=project_name, time_series=[series]
        )
        
        logger.info(f"Métrica enviada: {metric_type} = {value}")
    except Exception as e:
        logger.error(f"Erro ao enviar métrica: {e}")


@app.route("/health", methods=["GET"])
def health():
    """Endpoint de health check"""
    return jsonify({"status": "ok", "service": SERVICE_NAME}), 200


@app.route("/api/process", methods=["POST"])
def process():
    """
    Endpoint de exemplo que processa dados e envia métricas
    """
    start_time = time.time()
    
    try:
        data = request.get_json()
        
        # Simular processamento
        processing_time = 0.5  # segundos
        time.sleep(processing_time)
        
        # Enviar métrica de tempo de processamento
        write_metric(
            "queue/processing_time",
            processing_time,
            labels={"endpoint": "/api/process"}
        )
        
        # Enviar métrica de requisições processadas
        write_metric(
            "requests/processed",
            1,
            labels={"endpoint": "/api/process", "status": "success"}
        )
        
        elapsed = time.time() - start_time
        
        return jsonify({
            "status": "processed",
            "processing_time": processing_time,
            "elapsed_time": elapsed
        }), 200
        
    except Exception as e:
        logger.error(f"Erro ao processar: {e}")
        
        # Enviar métrica de erro
        write_metric(
            "requests/processed",
            1,
            labels={"endpoint": "/api/process", "status": "error"}
        )
        
        return jsonify({"error": str(e)}), 500


@app.route("/api/metrics", methods=["GET"])
def get_metrics():
    """Endpoint para visualizar métricas enviadas"""
    return jsonify({
        "project_id": PROJECT_ID,
        "service": SERVICE_NAME,
        "custom_metrics": [
            "custom.googleapis.com/queue/processing_time",
            "custom.googleapis.com/requests/processed"
        ]
    }), 200


if __name__ == "__main__":
    port = int(os.environ.get("PORT", 8080))
    app.run(host="0.0.0.0", port=port, debug=False)


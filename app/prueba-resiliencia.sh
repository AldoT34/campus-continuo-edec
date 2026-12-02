#!/usr/bin/env bash
# Prueba controlada de resiliencia y detección de duplicados - Campus Continuo EDEC
set -euo pipefail

RG="rg-campuscontinuo-dev"

echo "1. Obteniendo recursos de Service Bus y Function App en $RG..."
SB_NAME=$(az servicebus namespace list -g "$RG" --query "[0].name" -o tsv)
QUEUE_NAME=$(az servicebus queue list -g "$RG" --namespace-name "$SB_NAME" --query "[0].name" -o tsv)
FUNC_NAME=$(az functionapp list -g "$RG" --query "[0].name" -o tsv)

echo "   Namespace: $SB_NAME | Cola: $QUEUE_NAME | App/Consumidor: $FUNC_NAME"

echo "2. Verificando que la detección de duplicados esté activa en la cola..."
az servicebus queue update \
  --resource-group "$RG" \
  --namespace-name "$SB_NAME" \
  --name "$QUEUE_NAME" \
  --enable-duplicate-detection true \
  --duplicate-detection-history-time-window PT10M \
  --output none

echo "3. Deteniendo el consumidor ($FUNC_NAME) para simular caída..."
az functionapp stop --resource-group "$RG" --name "$FUNC_NAME"
echo "   Consumidor detenido. Mensajes acumulados actuales:"
az servicebus queue show -g "$RG" --namespace-name "$SB_NAME" -n "$QUEUE_NAME" --query "countDetails.activeMessageCount" -o tsv

echo "4. Ahora envía mensajes desde Service Bus Explorer (Portal) con MessageId = CC-2026-000101 (y repítelo para probar duplicados)."
echo "   Cuando hayas tomado tu captura de mensajes retenidos, presiona [ENTER] para reactivar el consumidor..."
read -r

echo "5. Reactivando el consumidor ($FUNC_NAME)..."
az functionapp start --resource-group "$RG" --name "$FUNC_NAME"
sleep 15

echo "6. Verificando drenado de cola (debe bajar a 0):"
az servicebus queue show -g "$RG" --namespace-name "$SB_NAME" -n "$QUEUE_NAME" --query "countDetails.{Activos:activeMessageCount, DLQ:deadLetterMessageCount}" -o table

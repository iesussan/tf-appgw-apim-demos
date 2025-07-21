#!/bin/bash

FUNCTION_APP_NAME=${1:-func-hello-world-9ecfis8r}

echo "Deployando Function App: $FUNCTION_APP_NAME"

# Install dependencies
echo "Instalando dependencias..."
npm install

# Deploy to Azure Function App
echo "Desplegando a Azure..."
func azure functionapp publish $FUNCTION_APP_NAME --javascript

echo "Deploy completado para $FUNCTION_APP_NAME"

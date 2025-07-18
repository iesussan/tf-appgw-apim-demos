# Azure Function - Bye Function

Esta es una función Azure simple que responde "Goodbye! See you later!" a solicitudes GET.

## Estructura del Proyecto

```
bye-function/
├── package.json              # Dependencias de Node.js
├── host.json                 # Configuración global de la Function App
├── index.js                  # Punto de entrada principal
├── local.settings.json       # Configuración local (no versionar)
├── .funcignore              # Archivos a ignorar durante el despliegue
├── src/
│   └── functions/
│       ├── bye.js           # Código de la función HTTP
│       └── bye.json         # Configuración del binding (legacy)
└── README.md
```

## Configuración

La función está configurada con:
- **Trigger**: HTTP GET
- **Auth Level**: Anonymous (sin autenticación)
- **Route**: `/api/bye-function`
- **Runtime**: Node.js 18

## Respuesta

La función responde con un JSON que incluye:
```json
{
  "message": "Goodbye! See you later!",
  "timestamp": "2025-01-16T...",
  "method": "GET",
  "url": "..."
}
```

## Despliegue

### Prerrequisitos
1. Node.js 18+
2. Azure Functions Core Tools v4
3. Azure CLI

### Pasos para desplegar

1. **Instalar dependencias**:
   ```bash
   cd function-app
   npm install
   ```

2. **Desplegar desde Terraform**:
   ```bash
   cd ../infra
   terraform apply
   ```

3. **Desplegar código de la función** (después de que Terraform cree la infraestructura):
   ```bash
   cd ../function-app
   
   # Login en Azure
   az login
   
   # Desplegar la función
   func azure functionapp publish func-hello-world-[RANDOM_STRING] --javascript
   ```

### Testing Local

Para probar localmente:
```bash
cd function-app
npm install
func start --javascript --port 7072
```

Luego visitar: `http://localhost:7072/api/hello`

### Ejemplo de respuesta:
```json
{
  "message": "Hello World",
  "timestamp": "2025-01-16T19:21:37.225Z",
  "method": "GET",
  "url": "http://localhost:7072/api/hello"
}
```

### Testing en Azure

Una vez desplegado, la función estará disponible en:
`https://func-hello-world-[RANDOM_STRING].azurewebsites.net/api/hello`

## Integración con Application Gateway

Una vez desplegada, puedes integrar esta función con el Application Gateway agregando un nuevo backend pool que apunte a la URL de la Function App.

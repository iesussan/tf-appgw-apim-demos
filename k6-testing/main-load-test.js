import http from 'k6/http';
import { check, sleep } from 'k6';
import { Counter, Rate, Trend } from 'k6/metrics';
import { textSummary } from 'https://jslib.k6.io/k6-summary/0.0.1/index.js';

// Custom metrics para tracking granular
const helloErrors = new Counter('hello_function_errors');
const byeErrors = new Counter('bye_function_errors');
const helloResponseTime = new Trend('hello_function_response_time');
const byeResponseTime = new Trend('bye_function_response_time');
const helloSuccessRate = new Rate('hello_function_success_rate');
const byeSuccessRate = new Rate('bye_function_success_rate');

// Configuration
const BASE_APIM_URL = 'https://apim-demo-appgw-westus.azure-api.net';

const endpoints = {
  hello: `${BASE_APIM_URL}/functions/hello-function`,
  bye: `${BASE_APIM_URL}/bye/bye-function`
};

// Error rates que cambian cada 3 minutos (5 phases de 3 minutos = 15 minutos total)
const phases = [
  { name: 'Phase 1', hello: 40, bye: 50 },  // 0-3 min: Sin errores
  { name: 'Phase 2', hello: 30, bye: 30 },  // 3-6 min: Errores ligeros
  { name: 'Phase 3', hello: 30, bye: 30 },  // 6-9 min: Errores moderados
  { name: 'Phase 4', hello: 20, bye: 30 },  // 9-12 min: Bye con muchos errores
  { name: 'Phase 5', hello: 10, bye: 40 },  // 12-15 min: Hello con errores
  { name: 'Phase 6', hello: 0, bye: 0 },    // 12-15 min: Hello con errores
  { name: 'Phase 7', hello: 0, bye: 0 },    // 12-15 min: Hello con errores
  { name: 'Phase 8', hello: 0, bye: 0 },    // 12-15 min: Hello con errores
];

// Generar scenarios dinámicamente basado en phases
function generateScenarios() {
  const scenarios = {};
  
  phases.forEach((phase, index) => {
    const phaseNumber = index + 1;
    const startTime = `${index * 3}m`;
    
    // Hello Function scenario
    scenarios[`hello_phase${phaseNumber}`] = {
      executor: 'constant-vus',
      vus: 5,
      duration: '2m',
      startTime: startTime,
      env: { ENDPOINT: 'hello', ERROR_RATE: phase.hello.toString(), PHASE: phaseNumber.toString() },
      tags: { scenario: `hello_phase${phaseNumber}`, endpoint: 'hello' }
    };
    
    // Bye Function scenario
    scenarios[`bye_phase${phaseNumber}`] = {
      executor: 'constant-vus',
      vus: 5,
      duration: '2m',
      startTime: startTime,
      env: { ENDPOINT: 'bye', ERROR_RATE: phase.bye.toString(), PHASE: phaseNumber.toString() },
      tags: { scenario: `bye_phase${phaseNumber}`, endpoint: 'bye' }
    };
  });
  
  return scenarios;
}

export let options = {
  scenarios: generateScenarios(),
  
  thresholds: {
    // Thresholds globales
    http_req_duration: ['p(95)<2000'], // 95% de requests < 2s
    http_req_failed: ['rate<0.1'],     // Error rate < 10%
    
    // Thresholds específicos por endpoint
    'hello_function_success_rate': ['rate>0.8'], // Hello success rate > 80%
    'bye_function_success_rate': ['rate>0.7'],   // Bye success rate > 70%
    'hello_function_response_time': ['p(95)<1500'],
    'bye_function_response_time': ['p(95)<1500']
  }
};

export default function () {
  const endpoint = __ENV.ENDPOINT;
  const errorRate = parseInt(__ENV.ERROR_RATE || '0');
  const phase = __ENV.PHASE;
  
  // Determinar si inyectar error
  const shouldInjectError = Math.random() * 100 < errorRate;
  
  // Construir URL con query parameters para error injection
  let url = endpoints[endpoint];
  if (shouldInjectError) {
    url += '?error=true';
  }
  
  // Log de inicio de phase (solo primera iteración)
  if (__ITER === 0) {
    console.log(`Starting ${endpoint} Phase ${phase} with ${errorRate}% error rate`);
  }
  
  // Hacer request
  const response = http.get(url, {
    headers: {
      'User-Agent': `k6-load-test-${endpoint}-phase${phase}`,
      'X-Test-Phase': phase,
      'X-Expected-Error-Rate': errorRate.toString()
    },
    timeout: '30s'
  });
  
  // Validaciones
  const isSuccess = check(response, {
    [`${endpoint}_status_is_200_or_500`]: (r) => r.status === 200 || r.status === 500,
    [`${endpoint}_response_time_ok`]: (r) => r.timings.duration < 3000,
    [`${endpoint}_has_response_body`]: (r) => r.body && r.body.length > 0
  });
  
  // Record custom metrics
  if (endpoint === 'hello') {
    helloResponseTime.add(response.timings.duration);
    helloSuccessRate.add(response.status === 200);
    if (response.status !== 200) {
      helloErrors.add(1);
    }
  } else if (endpoint === 'bye') {
    byeResponseTime.add(response.timings.duration);
    byeSuccessRate.add(response.status === 200);
    if (response.status !== 200) {
      byeErrors.add(1);
    }
  }
  
  // Log errores inesperados
  if (response.status !== 200 && response.status !== 500) {
    console.log(`Unexpected status ${response.status} for ${endpoint} in phase ${phase}`);
  }
  
  // Pequeña pausa entre requests
  sleep(1);
}

export function handleSummary(data) {
  return {
    'summary.txt': textSummary(data, { indent: ' ', enableColors: false }),
    'summary.json': JSON.stringify(data, null, 2),
  };
}

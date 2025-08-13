// Configuration file for k6 load testing
// Centraliza todas las configuraciones para fácil modificación

export const config = {
  // Base URLs
  apim: {
    baseUrl: 'https://apim-demo-appgw-westus.azure-api.net',
    endpoints: {
      hello: '/functions/hello-function',
      bye: '/bye/bye-function'
    }
  },
  
  // Test configuration
  test: {
    totalDuration: '15m',
    phaseDuration: '3m',
    vusPerEndpoint: 5,
    requestPause: 1, // seconds between requests
    timeout: '30s'
  },
  
  // Error injection phases
  phases: [
    {
      name: 'Phase 1 - Baseline',
      duration: '3m',
      startTime: '0s',
      hello: { errorRate: 0, description: 'Sin errores' },
      bye: { errorRate: 0, description: 'Sin errores' }
    },
    {
      name: 'Phase 2 - Light Errors',
      duration: '3m',
      startTime: '3m',
      hello: { errorRate: 10, description: 'Errores ligeros' },
      bye: { errorRate: 25, description: 'Errores moderados' }
    },
    {
      name: 'Phase 3 - Moderate Errors',
      duration: '3m',
      startTime: '6m',
      hello: { errorRate: 30, description: 'Errores moderados' },
      bye: { errorRate: 15, description: 'Errores ligeros' }
    },
    {
      name: 'Phase 4 - Bye Heavy Errors',
      duration: '3m',
      startTime: '9m',
      hello: { errorRate: 5, description: 'Errores mínimos' },
      bye: { errorRate: 40, description: 'Errores altos' }
    },
    {
      name: 'Phase 5 - Hello Moderate Errors',
      duration: '3m',
      startTime: '12m',
      hello: { errorRate: 20, description: 'Errores moderados' },
      bye: { errorRate: 10, description: 'Errores ligeros' }
    }
  ],
  
  // Thresholds
  thresholds: {
    global: {
      http_req_duration: ['p(95)<2000'],
      http_req_failed: ['rate<0.1']
    },
    hello: {
      success_rate: ['rate>0.8'],
      response_time: ['p(95)<1500']
    },
    bye: {
      success_rate: ['rate>0.7'],
      response_time: ['p(95)<1500']
    }
  },
  
  // Headers para requests
  headers: {
    default: {
      'User-Agent': 'k6-load-test',
      'Accept': 'application/json',
      'Content-Type': 'application/json'
    }
  },
  
  // Error injection configuration
  errorInjection: {
    queryParam: 'error',
    timeoutParam: 'timeout',
    delayParam: 'delay',
    
    // Error types to inject
    errorTypes: {
      serverError: { status: 500, param: 'error=true' },
      timeout: { status: 0, param: 'timeout=true' },
      badRequest: { status: 400, param: 'error=400' },
      tooManyRequests: { status: 429, param: 'error=429' }
    }
  },
  
  // Monitoring and reporting
  monitoring: {
    enableDetailedLogging: true,
    logInterval: 30, // seconds
    
    // Custom metrics to track
    customMetrics: [
      'hello_function_errors',
      'bye_function_errors',
      'hello_function_response_time',
      'bye_function_response_time',
      'hello_function_success_rate',
      'bye_function_success_rate'
    ],
    
    // Output formats
    outputs: {
      summary: true,
      json: true,
      csv: false,
      influxdb: false
    }
  }
};

// Utility functions
export const utils = {
  // Build full URL for endpoint
  buildUrl: (endpoint, errorConfig = null) => {
    const baseUrl = config.apim.baseUrl;
    const path = config.apim.endpoints[endpoint];
    let url = `${baseUrl}${path}`;
    
    if (errorConfig) {
      const params = new URLSearchParams();
      if (errorConfig.error) params.append('error', 'true');
      if (errorConfig.timeout) params.append('timeout', 'true');
      if (errorConfig.delay) params.append('delay', errorConfig.delay.toString());
      
      if (params.toString()) {
        url += `?${params.toString()}`;
      }
    }
    
    return url;
  },
  
  // Get phase configuration by index
  getPhaseConfig: (phaseIndex) => {
    if (phaseIndex < 0 || phaseIndex >= config.phases.length) {
      throw new Error(`Invalid phase index: ${phaseIndex}`);
    }
    return config.phases[phaseIndex];
  },
  
  // Generate headers for request
  generateHeaders: (endpoint, phase) => {
    return {
      ...config.headers.default,
      'X-Test-Endpoint': endpoint,
      'X-Test-Phase': phase.toString(),
      'X-Test-Timestamp': new Date().toISOString()
    };
  },
  
  // Determine if error should be injected
  shouldInjectError: (errorRate) => {
    return Math.random() * 100 < errorRate;
  },
  
  // Format phase summary for logging
  formatPhaseSummary: (phase) => {
    return `${phase.name}: Hello ${phase.hello.errorRate}% (${phase.hello.description}), ` +
           `Bye ${phase.bye.errorRate}% (${phase.bye.description})`;
  }
};

// Environment variable overrides
export const getEnvConfig = () => {
  const envOverrides = {};
  
  // Allow environment variables to override config
  if (__ENV.BASE_URL) {
    envOverrides.baseUrl = __ENV.BASE_URL;
  }
  
  if (__ENV.VUS) {
    envOverrides.vusPerEndpoint = parseInt(__ENV.VUS);
  }
  
  if (__ENV.DURATION) {
    envOverrides.totalDuration = __ENV.DURATION;
  }
  
  if (__ENV.PAUSE) {
    envOverrides.requestPause = parseInt(__ENV.PAUSE);
  }
  
  return envOverrides;
};

export default config;

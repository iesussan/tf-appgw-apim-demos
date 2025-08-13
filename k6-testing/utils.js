// Utility functions for k6 load testing
// Funciones reutilizables para manejo de requests, logging y validaciones

import { check } from 'k6';
import { config } from './config.js';

/**
 * Make HTTP request with error injection and validation
 * @param {string} endpoint - 'hello' or 'bye'
 * @param {number} errorRate - Percentage of errors to inject (0-100)
 * @param {string} phase - Current phase number/name
 * @param {object} customHeaders - Additional headers to include
 * @returns {object} Response object with validation results
 */
export function makeRequest(endpoint, errorRate, phase, customHeaders = {}) {
  const shouldError = Math.random() * 100 < errorRate;
  
  // Build URL with error injection if needed
  const errorConfig = shouldError ? { error: true } : null;
  const url = buildUrl(endpoint, errorConfig);
  
  // Prepare headers
  const headers = {
    ...config.headers.default,
    'X-Test-Endpoint': endpoint,
    'X-Test-Phase': phase.toString(),
    'X-Test-Timestamp': new Date().toISOString(),
    'X-Expected-Error-Rate': errorRate.toString(),
    ...customHeaders
  };
  
  // Make request with timeout
  const response = http.get(url, {
    headers: headers,
    timeout: config.test.timeout
  });
  
  // Add metadata to response
  response._testMetadata = {
    endpoint: endpoint,
    phase: phase,
    errorRate: errorRate,
    expectedError: shouldError,
    url: url
  };
  
  return response;
}

/**
 * Build full URL for endpoint with optional error injection
 * @param {string} endpoint - 'hello' or 'bye'
 * @param {object} errorConfig - Error injection configuration
 * @returns {string} Complete URL
 */
export function buildUrl(endpoint, errorConfig = null) {
  const baseUrl = config.apim.baseUrl;
  const path = config.apim.endpoints[endpoint];
  let url = `${baseUrl}${path}`;
  
  if (errorConfig) {
    const params = new URLSearchParams();
    if (errorConfig.error) params.append('error', 'true');
    if (errorConfig.timeout) params.append('timeout', 'true');
    if (errorConfig.delay) params.append('delay', errorConfig.delay.toString());
    if (errorConfig.errorType) params.append('errorType', errorConfig.errorType);
    
    if (params.toString()) {
      url += `?${params.toString()}`;
    }
  }
  
  return url;
}

/**
 * Validate HTTP response according to test expectations
 * @param {object} response - HTTP response object
 * @param {string} endpoint - Endpoint name for specific validations
 * @returns {object} Validation results
 */
export function validateResponse(response, endpoint) {
  const metadata = response._testMetadata || {};
  
  const validations = {
    // Basic validations
    [`${endpoint}_has_status`]: (r) => r.status !== undefined,
    [`${endpoint}_status_is_valid`]: (r) => r.status === 200 || r.status === 500 || r.status === 400 || r.status === 429,
    [`${endpoint}_has_response_body`]: (r) => r.body && r.body.length > 0,
    [`${endpoint}_response_time_reasonable`]: (r) => r.timings.duration < 5000,
    
    // Content validations
    [`${endpoint}_content_type_json`]: (r) => {
      const contentType = r.headers['Content-Type'] || r.headers['content-type'];
      return !contentType || contentType.includes('application/json');
    }
  };
  
  // Add specific validations based on expected behavior
  if (metadata.expectedError) {
    validations[`${endpoint}_expected_error_status`] = (r) => r.status >= 400;
  } else {
    validations[`${endpoint}_expected_success_status`] = (r) => r.status === 200;
    
    // Additional validations for successful responses
    if (endpoint === 'hello') {
      validations[`${endpoint}_hello_message_present`] = (r) => {
        try {
          const body = JSON.parse(r.body);
          return body.message && body.message.includes('Hello');
        } catch (e) {
          return false;
        }
      };
    } else if (endpoint === 'bye') {
      validations[`${endpoint}_goodbye_message_present`] = (r) => {
        try {
          const body = JSON.parse(r.body);
          return body.message && body.message.includes('Goodbye');
        } catch (e) {
          return false;
        }
      };
    }
  }
  
  const results = check(response, validations);
  
  // Return detailed results
  return {
    passed: results,
    status: response.status,
    duration: response.timings.duration,
    expectedError: metadata.expectedError,
    endpoint: endpoint,
    phase: metadata.phase
  };
}

/**
 * Log phase transition with details
 * @param {string} endpoint - Current endpoint
 * @param {object} phase - Phase configuration
 * @param {number} iteration - Current iteration number
 */
export function logPhaseTransition(endpoint, phase, iteration) {
  if (iteration === 0) {
    console.log(`🔄 [${endpoint.toUpperCase()}] ${phase.name}`);
    console.log(`   Error Rate: ${phase[endpoint].errorRate}% (${phase[endpoint].description})`);
    console.log(`   Duration: ${phase.duration}`);
  }
}

/**
 * Log error details for debugging
 * @param {object} response - HTTP response object
 * @param {string} endpoint - Endpoint name
 * @param {string} phase - Phase name
 */
export function logErrorDetails(response, endpoint, phase) {
  const metadata = response._testMetadata || {};
  
  if (response.status !== 200 && !metadata.expectedError) {
    console.log(`⚠️  Unexpected error in ${endpoint} (${phase}):`);
    console.log(`   Status: ${response.status}`);
    console.log(`   URL: ${metadata.url}`);
    console.log(`   Duration: ${response.timings.duration}ms`);
    
    if (response.error) {
      console.log(`   Error: ${response.error}`);
    }
  }
}

/**
 * Calculate and log success metrics for endpoint
 * @param {Array} responses - Array of response objects
 * @param {string} endpoint - Endpoint name
 * @returns {object} Calculated metrics
 */
export function calculateEndpointMetrics(responses, endpoint) {
  if (!responses || responses.length === 0) return {};
  
  const successfulResponses = responses.filter(r => r.status === 200);
  const errorResponses = responses.filter(r => r.status >= 400);
  const totalRequests = responses.length;
  
  const metrics = {
    total_requests: totalRequests,
    successful_requests: successfulResponses.length,
    error_requests: errorResponses.length,
    success_rate: (successfulResponses.length / totalRequests * 100).toFixed(2),
    error_rate: (errorResponses.length / totalRequests * 100).toFixed(2),
    avg_response_time: (responses.reduce((sum, r) => sum + r.timings.duration, 0) / totalRequests).toFixed(2),
    max_response_time: Math.max(...responses.map(r => r.timings.duration)).toFixed(2),
    min_response_time: Math.min(...responses.map(r => r.timings.duration)).toFixed(2)
  };
  
  return metrics;
}

/**
 * Generate summary report for a test phase
 * @param {object} phaseData - Data collected during the phase
 * @returns {string} Formatted summary
 */
export function generatePhaseSummary(phaseData) {
  const { phase, hello, bye, duration } = phaseData;
  
  return `
📊 Phase Summary: ${phase.name}
═══════════════════════════════════════
Duration: ${duration}
Hello Function:
  - Requests: ${hello.total_requests}
  - Success Rate: ${hello.success_rate}%
  - Avg Response Time: ${hello.avg_response_time}ms
  
Bye Function:
  - Requests: ${bye.total_requests}
  - Success Rate: ${bye.success_rate}%
  - Avg Response Time: ${bye.avg_response_time}ms
`;
}

/**
 * Sleep with jitter to avoid thundering herd
 * @param {number} baseSeconds - Base sleep time in seconds
 * @param {number} jitterPercent - Jitter percentage (0-100)
 */
export function sleepWithJitter(baseSeconds, jitterPercent = 20) {
  const jitter = (Math.random() - 0.5) * (jitterPercent / 100) * baseSeconds;
  const sleepTime = Math.max(0.1, baseSeconds + jitter);
  sleep(sleepTime);
}

/**
 * Check if current iteration should log (to avoid spam)
 * @param {number} iteration - Current iteration
 * @param {number} interval - Log every N iterations
 * @returns {boolean} Whether to log
 */
export function shouldLog(iteration, interval = 10) {
  return iteration % interval === 0;
}

/**
 * Format bytes to human readable string
 * @param {number} bytes - Number of bytes
 * @returns {string} Formatted string
 */
export function formatBytes(bytes) {
  if (bytes === 0) return '0 Bytes';
  
  const k = 1024;
  const sizes = ['Bytes', 'KB', 'MB', 'GB'];
  const i = Math.floor(Math.log(bytes) / Math.log(k));
  
  return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
}

/**
 * Format duration to human readable string
 * @param {number} milliseconds - Duration in milliseconds
 * @returns {string} Formatted duration
 */
export function formatDuration(milliseconds) {
  const seconds = Math.floor(milliseconds / 1000);
  const minutes = Math.floor(seconds / 60);
  
  if (minutes > 0) {
    return `${minutes}m ${seconds % 60}s`;
  }
  return `${seconds}s`;
}

/**
 * Create custom tag for grouping metrics
 * @param {string} endpoint - Endpoint name
 * @param {string} phase - Phase name
 * @param {string} scenario - Scenario name
 * @returns {object} Tags object
 */
export function createTags(endpoint, phase, scenario) {
  return {
    endpoint: endpoint,
    phase: phase,
    scenario: scenario,
    timestamp: new Date().toISOString()
  };
}

export default {
  makeRequest,
  buildUrl,
  validateResponse,
  logPhaseTransition,
  logErrorDetails,
  calculateEndpointMetrics,
  generatePhaseSummary,
  sleepWithJitter,
  shouldLog,
  formatBytes,
  formatDuration,
  createTags
};

import http from 'k6/http';
import { check, sleep } from 'k6';
import encoding from 'k6/encoding';

export const options = {
    stages: [
        { duration: '30s', target: 20 },
        { duration: '1m', target: 50 },
        { duration: '2m', target: 100 },
        { duration: '30s', target: 0 },
    ],
    thresholds: {
        http_req_failed: ['rate<0.01'],
        http_req_duration: ['p(95)<1000'],
        checks: ['rate>0.99'],
    },
};

const BASE_URL = __ENV.BASE_URL || 'http://finance.test:8080';

const USERNAME = __ENV.BASIC_AUTH_USER;
const PASSWORD = __ENV.BASIC_AUTH_PASSWORD;

const headers = {};

if (USERNAME && PASSWORD) {
    headers.Authorization = `Basic ${encoding.b64encode(`${USERNAME}:${PASSWORD}`)}`;
}

export default function () {
    const response = http.get(`${BASE_URL}/api/accounts`, { headers });

    check(response, {
        'status is 200': (r) => r.status === 200,
    });

    sleep(0.1);
}
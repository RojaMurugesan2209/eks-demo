import http from 'k6/http';
import { check } from 'k6';
export const options = {
  stages: [
    { duration: '1m', target: 20 },
    { duration: '4m', target: 40 },
    { duration: '1m', target: 0 },
  ],
  thresholds: { http_req_failed: ['rate<0.01'] },
};
export default function () {
  check(http.get('http://web/work'), { ok: (r) => r.status === 200 });
}

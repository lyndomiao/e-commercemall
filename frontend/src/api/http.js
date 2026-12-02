function getApiBase() {
  const cfg = (typeof window !== 'undefined' && window.__APP_CONFIG__) || {};
  return String(cfg.API_BASE_URL || '').replace(/\/+$/, '');
}

async function request(method, url, body) {
  const opts = { method, headers: {} };
  if (body !== undefined) {
    opts.headers['Content-Type'] = 'application/json';
    opts.body = JSON.stringify(body);
  }

  const res = await fetch(`${getApiBase()}/api${url}`, opts);
  let data = null;
  try {
    data = await res.json();
  } catch {
    data = null;
  }

  if (!res.ok) {
    const message = (data && data.message) || `Request failed (${res.status})`;
    throw new Error(message);
  }
  return data;
}

const http = {
  get: (url) => request('GET', url),
  post: (url, body) => request('POST', url, body)
};

export default http;
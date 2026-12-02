export function formatETB(n) {
  const v = Number(n || 0);
  return `ETB ${v.toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;
}
export const states = ['Created','Funded','Delivered','Released','Refunded'];
export function allowed(invoice, role, now = Date.now()) {
  if (!invoice) return [];
  const expired = now >= invoice.deadline;
  const s = invoice.status;
  const actions = [];
  if (role === 'customer' && s === 0 && !expired) actions.push('fund');
  if (role === 'merchant' && s === 1 && !expired) actions.push('markDelivered');
  if (role === 'customer' && s === 2 && !expired) actions.push('release');
  if ([1,2].includes(s) && (role === 'merchant' || (role === 'customer' && expired))) actions.push('refund');
  return actions;
}
export function transition(invoice, role, action, now = Date.now()) {
  if (!allowed(invoice,role,now).includes(action)) throw Error('Action not permitted');
  return {...invoice,status:{fund:1,markDelivered:2,release:3,refund:4}[action]};
}

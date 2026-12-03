export function renderCheckout(flags, cart) {
  return { steps: ["address", "pay"], total: cart.total };
}

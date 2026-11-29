export function renderCheckout(cart) {
  return { steps: ["address", "pay"], total: cart.total };
}
